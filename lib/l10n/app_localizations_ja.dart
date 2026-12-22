// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get plannerPrevWeek => '前の週';

  @override
  String get convertToSection => 'セクションに変換';

  @override
  String get convertToStep => 'ステップに変換';

  @override
  String get addSection => 'セクションを追加';

  @override
  String get sectionLabel => 'セクション';

  @override
  String stepsSectionsCount(int steps, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps ステップ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections セクション',
    );
    return '$_temp0、$_temp1';
  }

  @override
  String get appTitle => 'Recipe Spellbook';

  @override
  String get navHome => 'ホーム';

  @override
  String get navCookbooks => 'レシピ本';

  @override
  String get navPlanner => 'プランナー';

  @override
  String get navShopping => '買い物';

  @override
  String get navSettings => '設定';

  @override
  String get homeGreeting => 'おかえりなさい！';

  @override
  String get homeQuickAccess => 'クイックアクセス';

  @override
  String get homeMealPlan => '今日の食事';

  @override
  String get homePinnedRecipes => '固定レシピ';

  @override
  String get homeRecentRecipes => '最近見たもの';

  @override
  String get homeNoMealsPlanned => '今日の食事が計画されていません';

  @override
  String get homeNoPinnedRecipes => '固定されたレシピがありません';

  @override
  String get homeNoRecentRecipes => '最近のレシピがありません';

  @override
  String get recipesTitle => 'レシピ';

  @override
  String get recipesEmpty => 'レシピがありません';

  @override
  String get recipesEmptySubtitle => '最初のレシピを追加して始めましょう';

  @override
  String get recipeAdd => 'レシピを追加';

  @override
  String get recipeEdit => 'レシピを編集';

  @override
  String get recipeDelete => 'レシピを削除';

  @override
  String get recipeDeleteConfirm => 'このレシピを削除してもよろしいですか？';

  @override
  String get recipeFavorite => 'お気に入りに追加';

  @override
  String get recipeUnfavorite => 'お気に入りから削除';

  @override
  String get recipePin => 'レシピを固定';

  @override
  String get recipeUnpin => '固定を解除';

  @override
  String get recipeShare => 'レシピを共有';

  @override
  String get recipePrint => 'レシピを印刷';

  @override
  String get recipeDuplicate => 'レシピを複製';

  @override
  String get recipeAddToMealPlan => '食事プランに追加';

  @override
  String get recipeAddToShoppingList => '買い物リストに追加';

  @override
  String get recipeStartCooking => '調理を始める';

  @override
  String get recipeFieldTitle => 'タイトル';

  @override
  String get recipeFieldDescription => '説明';

  @override
  String get recipeFieldIngredients => '材料';

  @override
  String get recipeFieldInstructions => '手順';

  @override
  String get recipeFieldNotes => 'メモ';

  @override
  String get notesTitle => 'メモ';

  @override
  String get recipeFieldServings => '人数';

  @override
  String get recipeFieldPrepTime => '準備時間';

  @override
  String get recipeFieldCookTime => '調理時間';

  @override
  String get recipeFieldTotalTime => '合計時間';

  @override
  String get recipeFieldSource => '出典';

  @override
  String get recipeFieldCourse => 'コース';

  @override
  String get recipeFieldCategory => 'カテゴリ';

  @override
  String get recipeFieldTags => 'タグ';

  @override
  String get recipeFieldRating => '評価';

  @override
  String get ratingCommon => 'コモン';

  @override
  String get ratingUncommon => 'アンコモン';

  @override
  String get ratingRare => 'レア';

  @override
  String get ratingEpic => 'エピック';

  @override
  String get ratingLegendary => 'レジェンダリー';

  @override
  String get ratingUnrated => '未評価';

  @override
  String get minutesAbbrev => '分';

  @override
  String get hoursAbbrev => '時間';

  @override
  String get servingsUnit => '人分';

  @override
  String get ingredientsTitle => '材料';

  @override
  String get ingredientsEmpty => '材料が追加されていません';

  @override
  String get ingredientAdd => '材料を追加';

  @override
  String get ingredientPlaceholder => '例：小麦粉 2カップ';

  @override
  String get instructionsTitle => '手順';

  @override
  String get instructionsEmpty => '手順が追加されていません';

  @override
  String get instructionAdd => 'ステップを追加';

  @override
  String get instructionPlaceholder => 'このステップを説明してください...';

  @override
  String stepNumber(int number) {
    return 'ステップ $number';
  }

  @override
  String get cookbooksTitle => 'レシピ本';

  @override
  String get cookbooksEmpty => 'レシピ本がありません';

  @override
  String get cookbookAdd => '新しいレシピ本';

  @override
  String get isbnScreenTitle => 'バーコードでレシピ本を追加';

  @override
  String get isbnAddFromBarcode => 'レシピ本のバーコードをスキャン';

  @override
  String get isbnAddFromBarcodeSubtitle => 'ISBNから紙のレシピ本を追加';

  @override
  String get isbnCreateBlank => '新しいレシピ本を作成';

  @override
  String get isbnCreateBlankSubtitle => '空のコレクションから始める';

  @override
  String get isbnPointCamera => '裏表紙のバーコードにカメラを向けてください';

  @override
  String get isbnTypeLabel => 'ISBN';

  @override
  String get isbnTypeHint => '978-0-00-000000-0';

  @override
  String get isbnTypeHelp => 'またはバーコードの上に印刷されたISBNを入力';

  @override
  String get isbnLookUp => '検索';

  @override
  String get isbnInvalid => '有効なISBNではないようです。10桁または13桁の数字を確認して、もう一度お試しください。';

  @override
  String get isbnLookingUp => '本を検索中…';

  @override
  String get isbnNotFound => 'この本はカタログに見つかりませんでした。詳細を入力すれば、そのまま追加できます。';

  @override
  String get isbnTitleLabel => 'タイトル';

  @override
  String get isbnAuthorLabel => '著者';

  @override
  String get isbnAddToLibrary => 'レシピ本として追加';

  @override
  String get isbnScanAnother => '別の本をスキャン';

  @override
  String get isbnAlreadyAdded => 'この本はすでにレシピ本に追加されています。';

  @override
  String get isbnOpenCookbook => 'レシピ本を開く';

  @override
  String get isbnAddedTitle => 'レシピ本に追加しました';

  @override
  String get isbnAddedBody => 'この本から作るレシピを追加しましょう。';

  @override
  String get isbnAddRecipes => 'この本のレシピを追加';

  @override
  String isbnPages(int count) {
    return '$countページ';
  }

  @override
  String get isbnScanBookDetected => '本のバーコードです。レシピ本スキャナーを開きます。';

  @override
  String get isbnCameraUnavailable => 'カメラを使用できません。下にISBNを入力することもできます。';

  @override
  String get bookScanAction => 'ページをスキャン';

  @override
  String get bookScanFromBook => 'この本のページをスキャン';

  @override
  String get bookScanIntroTitle => 'この本のページをスキャン';

  @override
  String bookScanIntroBody(String book) {
    return 'レシピのページを順番に撮影してください。読み取りはこのデバイス上で行われ、各レシピは$bookに保存されます。';
  }

  @override
  String get bookScanTipLightTitle => 'ページは平らに、明るい場所で';

  @override
  String get bookScanTipLightBody => '影や反ったページは読み取りにくくなります。';

  @override
  String get bookScanTipOrderTitle => '1ページずつ順番に';

  @override
  String get bookScanTipOrderBody => '次のページに続くレシピは、自動で1つにまとめられます。';

  @override
  String get bookScanTipPagesTitle => 'ページ番号も記録';

  @override
  String get bookScanTipPagesBody => '各レシピは掲載ページと一緒に保存されます。';

  @override
  String get bookScanStart => 'スキャンを開始';

  @override
  String get bookScanChoosePhotos => '代わりに写真を選ぶ';

  @override
  String get bookScanChoosePhotosShort => '写真を選ぶ';

  @override
  String get bookScanTile => '本のページ';

  @override
  String get bookScanMoreSubtitle => '紙のレシピ本のページをレシピに変換';

  @override
  String get bookScanPrivacy => 'ページはこのデバイス上で読み取られます。何もアップロードされません。';

  @override
  String get bookScanPrivacySynced => 'ページはこのデバイス上で読み取られます。追加したレシピは写真と一緒に同期されます。';

  @override
  String get bookScanCameraDenied => 'Recipe Spellbookのカメラへのアクセスがオフになっています。設定でオンにするか、撮影済みの写真を選んでください。';

  @override
  String get bookScanScannerFailed => 'スキャナーを開けませんでした。撮影済みの写真を選ぶことはできます。';

  @override
  String bookScanLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前回のスキャンが中断されました。$countページがまだこのデバイスに残っています。',
      one: '前回のスキャンが中断されました。そのページはまだこのデバイスに残っています。',
    );
    return '$_temp0';
  }

  @override
  String bookScanReadLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countページを読み取る',
    );
    return '$_temp0';
  }

  @override
  String get bookScanReadOnly => 'このレシピ本は閲覧のみのため、レシピを追加できません。';

  @override
  String get bookScanReadingTitle => 'ページを読み取り中';

  @override
  String bookScanReadingProgress(int current, int total) {
    return '$totalページ中$currentページ目';
  }

  @override
  String get bookScanFindingRecipes => 'レシピを検出中';

  @override
  String bookScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピが見つかりました',
      zero: 'レシピが見つかりませんでした',
    );
    return '$_temp0';
  }

  @override
  String bookScanPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countページ',
    );
    return '$_temp0';
  }

  @override
  String bookScanPage(String page) {
    return '$pageページ';
  }

  @override
  String bookScanPages(String pages) {
    return '$pagesページ';
  }

  @override
  String bookScanSource(String book, String page) {
    return '$book、$pageページ';
  }

  @override
  String bookScanSourcePages(String book, String pages) {
    return '$book、$pagesページ';
  }

  @override
  String get bookScanNoPageNumbers => 'ページ番号が見つかりません';

  @override
  String get bookScanSetPageNumbers => 'ページ番号を設定';

  @override
  String get bookScanChangePageNumbers => 'ページ番号';

  @override
  String get bookScanPageNumbersTitle => 'ページ番号';

  @override
  String get bookScanFirstPageLabel => '最初のページ';

  @override
  String get bookScanFirstPageHelp => '最初にスキャンしたページに印刷されている番号です。以降のページは順番に続きます。';

  @override
  String bookScanIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種の材料',
      zero: '材料なし',
    );
    return '$_temp0';
  }

  @override
  String bookScanStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countステップ',
      zero: '手順なし',
    );
    return '$_temp0';
  }

  @override
  String get bookScanIssueTitle => 'タイトルが必要です';

  @override
  String get bookScanIssueIngredients => '材料が見つかりません';

  @override
  String get bookScanIssueSteps => '手順が見つかりません';

  @override
  String get bookScanDuplicate => 'この本に登録済み';

  @override
  String get bookScanUntitled => '無題のレシピ';

  @override
  String get bookScanMergeNext => '次のレシピと結合';

  @override
  String get bookScanSplit => '2つに分割';

  @override
  String get bookScanDiscarded => 'レシピを破棄しました';

  @override
  String get bookScanMerged => 'レシピを結合しました';

  @override
  String get bookScanSplitHelp => '2つ目のレシピが始まる行をタップしてください。';

  @override
  String get bookScanSplitEditedNote => 'どちらの部分もページから読み直されるため、このレシピへの編集内容は置き換えられます。';

  @override
  String get bookScanSplitFailed => 'その行から2つ目のレシピを始めることはできません。';

  @override
  String bookScanAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを追加',
    );
    return '$_temp0';
  }

  @override
  String bookScanAdding(int current, int total) {
    return '$total件中$current件を追加中';
  }

  @override
  String bookScanAdded(int count, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$bookに$count件のレシピを追加しました',
    );
    return '$_temp0';
  }

  @override
  String bookScanAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを追加できませんでした',
    );
    return '$_temp0';
  }

  @override
  String get bookScanChooseCookbookTitle => 'レシピ本を選択';

  @override
  String get bookScanChooseCookbook => 'スキャンしたレシピの追加先となるレシピ本を選んでください。';

  @override
  String get bookScanNoCookbook => 'レシピを追加できるレシピ本がありません。';

  @override
  String bookScanCookbookGoneChoose(String book) {
    return '$bookはこのデバイスにもうありません。これらのレシピの追加先となるレシピ本を選んでください。';
  }

  @override
  String bookScanCookbookGone(String book) {
    return '$bookはこのデバイスにもうありません。また、これらのレシピを追加できる他のレシピ本もありません。';
  }

  @override
  String get bookScanMore => 'さらにページをスキャン';

  @override
  String get bookScanEmptyTitle => 'レシピが見つかりませんでした';

  @override
  String get bookScanEmptyBody => 'ページは読み取れましたが、レシピらしいものはありませんでした。ページ全体が写るように撮影して、もう一度お試しください。';

  @override
  String get bookScanNothingReadTitle => '何も読み取れませんでした';

  @override
  String bookScanNothingReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countページのいずれも読み取れませんでした。明るい場所で、ページ全体が写るように撮影して、もう一度お試しください。',
      one: 'ページを読み取れませんでした。明るい場所で、ページ全体が写るように撮影して、もう一度お試しください。',
    );
    return '$_temp0';
  }

  @override
  String get bookScanNothingLeftTitle => '追加するものはもうありません';

  @override
  String get bookScanNothingLeftBody => '見つかったレシピはすべて追加または破棄されました。さらにページをスキャンするか、前の画面に戻ってください。';

  @override
  String get bookScanTryAgain => 'もう一度スキャン';

  @override
  String bookScanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countページを読み取れませんでした。足りない部分を追加するには、もう一度スキャンしてください。',
    );
    return '$_temp0';
  }

  @override
  String bookScanUnreadPhotos(int count, String photos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$photos枚目の写真を読み取れませんでした。足りない部分を追加するには、そのページをもう一度スキャンしてください。',
    );
    return '$_temp0';
  }

  @override
  String get bookScanDiscardTitle => 'このスキャンを破棄しますか？';

  @override
  String bookScanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '見つかった$count件のレシピは追加されません。',
      one: '見つかったレシピは追加されません。',
    );
    return '$_temp0';
  }

  @override
  String get bookScanKeepReviewing => '確認を続ける';

  @override
  String get bookScanEditTitle => 'レシピを編集';

  @override
  String get bookScanFieldPage => 'ページ';

  @override
  String get bookScanFieldSteps => '手順';

  @override
  String get bookScanIngredientsHelp => '1行に1つずつ入力します。行末にコロン（:）を付けると見出しになります。';

  @override
  String get bookScanStepsHelp => '1行に1ステップずつ入力します。';

  @override
  String get bookScanViewPage => 'ページを表示';

  @override
  String bookScanPageOf(int current, int total) {
    return '$totalページ中$currentページ目';
  }

  @override
  String get bookScanOptions => 'その他のオプション';

  @override
  String get recipeSourceOpen => '出典を開く';

  @override
  String get cookbookEdit => 'レシピ本を編集';

  @override
  String get cookbookDelete => 'レシピ本を削除';

  @override
  String get cookbookDeleteConfirm => 'このレシピ本とすべてのレシピを削除しますか？';

  @override
  String cookbookRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のレシピ',
    );
    return '$_temp0';
  }

  @override
  String get shoppingDeli => 'デリ';

  @override
  String get shoppingCannedGoods => '缶詰・スープ';

  @override
  String get shoppingCondiments => '調味料・ソース';

  @override
  String get shoppingGrainsAndPasta => '穀物・パスタ・米';

  @override
  String get shoppingCookingAndBaking => '料理・製菓';

  @override
  String get shoppingBreakfastCereal => '朝食・シリアル';

  @override
  String get shoppingBeerWineSpirits => 'ビール・ワイン・スピリッツ';

  @override
  String get shoppingBaby => 'ベビー用品';

  @override
  String get shoppingPet => 'ペット用品';

  @override
  String get shoppingHousehold => '日用品';

  @override
  String get shoppingPersonalCare => 'パーソナルケア';

  @override
  String get plannerTitle => '食事プランナー';

  @override
  String get plannerEmpty => '食事が計画されていません';

  @override
  String get plannerEmptySubtitle => '＋をタップして食事を追加';

  @override
  String get plannerAddMeal => '食事を追加';

  @override
  String get plannerToday => '今日';

  @override
  String get plannerThisWeek => '今週';

  @override
  String get plannerBreakfast => '朝食';

  @override
  String get plannerLunch => '昼食';

  @override
  String get plannerDinner => '夕食';

  @override
  String get plannerSnack => 'おやつ';

  @override
  String get shoppingTitle => '買い物リスト';

  @override
  String get addFirstItem => '最初のアイテムを追加';

  @override
  String get addAMeal => '食事を追加';

  @override
  String get clearFilters => 'フィルターをクリア';

  @override
  String get shoppingEmpty => 'リストが空です';

  @override
  String get shoppingEmptySubtitle => '商品を追加するかレシピからインポートしてください';

  @override
  String get shoppingAddItem => '商品を追加...';

  @override
  String get shoppingCheckedItems => 'チェック済み商品';

  @override
  String get shoppingClearChecked => 'チェック済みを削除';

  @override
  String get shoppingClearAll => 'すべて削除';

  @override
  String get shoppingCategories => '買い物カテゴリ';

  @override
  String get shoppingUncategorized => 'カテゴリなし';

  @override
  String shoppingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個',
    );
    return '$_temp0';
  }

  @override
  String get shoppingSharedLabel => '共有中';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get settingsThemeMode => 'テーマモード';

  @override
  String get settingsThemeModeSystem => 'システム';

  @override
  String get settingsThemeModeLight => 'ライト';

  @override
  String get settingsThemeModeDark => 'ダーク';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsMeasurements => '単位';

  @override
  String get settingsMeasurementsUS => 'US（カップ、オンス）';

  @override
  String get settingsMeasurementsMetric => 'メートル（ml、g）';

  @override
  String get settingsKitchenBuddy => 'キッチンバディ';

  @override
  String get settingsKitchenBuddySubtitle => 'コインで着せ替えできる、かわいいシェフの相棒';

  @override
  String get settingsRecipes => 'レシピ';

  @override
  String get settingsManageCourses => 'コースを管理';

  @override
  String get settingsManageCategories => 'カテゴリを管理';

  @override
  String get settingsManageTags => 'タグを管理';

  @override
  String get settingsData => 'データ';

  @override
  String get settingsExport => 'データをエクスポート';

  @override
  String get settingsExportSubtitle => 'レシピをバックアップ';

  @override
  String get settingsImport => 'データをインポート';

  @override
  String get settingsImportSubtitle => 'バックアップから復元';

  @override
  String get settingsImportFromApps => '他のアプリからインポート';

  @override
  String get settingsImportFromAppsSubtitle => 'Paprika、Crouton、Melaなど';

  @override
  String get settingsAbout => 'アプリについて';

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get settingsPrivacy => 'プライバシーポリシー';

  @override
  String get settingsTerms => '利用規約';

  @override
  String get settingsFeedback => 'フィードバックを送る';

  @override
  String get importTitle => 'インポート';

  @override
  String get importCreate => '作成';

  @override
  String get importCreateSubtitle => '自分のレシピを書く';

  @override
  String get importSubtitle => 'URL、画像またはファイルから';

  @override
  String get importChooseMethod => 'レシピをどのように追加しますか？';

  @override
  String get importProgress => 'レシピをインポート中...';

  @override
  String get importFromURL => 'URLから';

  @override
  String get importFromImage => '画像から';

  @override
  String get importFromFile => 'ファイルから';

  @override
  String get importFromText => 'テキストからインポート';

  @override
  String get importProcessing => '処理中...';

  @override
  String get importSuccess => 'レシピを正常にインポートしました';

  @override
  String get importError => 'レシピのインポートに失敗しました';

  @override
  String get importBulkTitle => 'レシピをインポート';

  @override
  String importBulkFound(int count) {
    return '$count件のレシピが見つかりました';
  }

  @override
  String get importBulkImportAll => 'すべてインポート';

  @override
  String get importBulkImportFirst => '最初をインポート';

  @override
  String get searchTitle => '検索';

  @override
  String get searchHint => 'レシピを検索...';

  @override
  String get searchNoResults => 'レシピが見つかりません';

  @override
  String get searchFilters => 'フィルター';

  @override
  String get actionSave => '保存';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionDelete => '削除';

  @override
  String get actionEdit => '編集';

  @override
  String get actionAdd => '追加';

  @override
  String get actionDone => '完了';

  @override
  String get actionClose => '閉じる';

  @override
  String get actionConfirm => '確認';

  @override
  String get actionUndo => '元に戻す';

  @override
  String get actionRetry => '再試行';

  @override
  String get actionCopy => 'コピー';

  @override
  String get actionPaste => '貼り付け';

  @override
  String get actionOk => 'OK';

  @override
  String get actionShare => '共有';

  @override
  String get actionClear => 'クリア';

  @override
  String get errorGeneric => 'エラーが発生しました';

  @override
  String get errorNetwork => 'ネットワークエラー。接続を確認してください。';

  @override
  String get errorNotFound => '見つかりません';

  @override
  String get errorInvalidURL => '無効なURL';

  @override
  String get successSaved => '正常に保存しました';

  @override
  String get successDeleted => '正常に削除しました';

  @override
  String get successCopied => 'クリップボードにコピーしました';

  @override
  String get confirmDeleteTitle => '削除の確認';

  @override
  String get confirmDeleteMessage => 'この操作は取り消せません。';

  @override
  String get emptyStateTitle => 'まだ何もありません';

  @override
  String get emptyStateSubtitle => '最初のアイテムを追加して始めましょう';

  @override
  String get dateToday => '今日';

  @override
  String get dateYesterday => '昨日';

  @override
  String get dateTomorrow => '明日';

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分',
    );
    return '$_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間',
    );
    return '$_temp0';
  }

  @override
  String get trashTitle => 'ゴミ箱';

  @override
  String get trashEmpty => 'ゴミ箱は空です';

  @override
  String get trashEmptySubtitle => '削除されたレシピは30日間ここに保存されます';

  @override
  String get trashRestore => '復元';

  @override
  String get trashRestored => '復元しました';

  @override
  String get trashDeletePermanently => '完全に削除';

  @override
  String get trashEmptyTrash => 'ゴミ箱を空にする';

  @override
  String get trashEmptyConfirm => 'ゴミ箱内のすべてのレシピが完全に削除されます。この操作は取り消せません。';

  @override
  String get trashEmptied => 'ゴミ箱を空にしました';

  @override
  String get trashDeleted => '削除しました';

  @override
  String get trashDeletedToday => '今日削除';

  @override
  String get trashDeletedYesterday => '昨日削除';

  @override
  String trashDeletedDaysAgo(int days) {
    return '$days日前に削除';
  }

  @override
  String get trashExpiresToday => '今日期限切れ';

  @override
  String trashDaysLeft(int days) {
    return '残り$days日';
  }

  @override
  String get cookingModeTitle => '調理モード';

  @override
  String get cookingSetTimer => 'タイマーを設定';

  @override
  String get cookingTimerDone => 'タイマー完了！';

  @override
  String get cookingTimerFinished => 'タイマーが終了しました。';

  @override
  String get cookingExitTitle => '調理モードを終了しますか？';

  @override
  String get cookingExitMessage => '進捗が失われます。';

  @override
  String get cookingExit => '終了';

  @override
  String get cookingFinish => '完了';

  @override
  String get taxonomyAddCourse => 'コースを追加';

  @override
  String get taxonomyEditCourse => 'コースを編集';

  @override
  String get taxonomyDeleteCourse => 'コースを削除しますか？';

  @override
  String get taxonomyAddCategory => 'カテゴリを追加';

  @override
  String get taxonomyEditCategory => 'カテゴリを編集';

  @override
  String get taxonomyDeleteCategory => 'カテゴリを削除しますか？';

  @override
  String get taxonomyBuiltIn => '組み込み';

  @override
  String get taxonomyCustom => 'カスタム';

  @override
  String get taxonomyRestoreDefaults => 'デフォルトに戻す';

  @override
  String get taxonomyDefaultsRestored => 'カスタムアイテムが削除され、デフォルトが復元されました';

  @override
  String get taxonomyCourseName => 'コース名';

  @override
  String get taxonomyCourseNameHint => '例：ブランチ、前菜';

  @override
  String get taxonomyCategoryName => 'カテゴリ名';

  @override
  String get taxonomyCategoryNameHint => '例：グルテンフリー、低糖質';

  @override
  String get taxonomyEmojiHint => '絵文字フィールドをタップして編集';

  @override
  String taxonomyDeleteCourseMessage(String name) {
    return '「$name」を削除しますか？このコースのレシピはカテゴリなしになります。';
  }

  @override
  String taxonomyDeleteCategoryMessage(String name) {
    return '「$name」を削除しますか？このカテゴリのレシピはカテゴリなしになります。';
  }

  @override
  String get settingsQuickAccess => 'クイックアクセス';

  @override
  String get settingsPlaceholders => 'デフォルト画像';

  @override
  String get actionView => '表示';

  @override
  String get browseViewAll => 'すべてのレシピを表示';

  @override
  String browseRecipesTotal(int count) {
    return '合計$count件のレシピ';
  }

  @override
  String get browseCourses => 'コース';

  @override
  String get browseCategories => 'カテゴリ';

  @override
  String get browseNoCourse => 'コースなし';

  @override
  String get browseUncategorized => 'カテゴリなし';

  @override
  String get favoritesTitle => 'お気に入り';

  @override
  String get favoritesEmpty => 'お気に入りのレシピがありません';

  @override
  String get favoritesEmptySubtitle => 'レシピの星をタップしてここに追加';

  @override
  String get favoritesRemoved => 'お気に入りから削除しました';

  @override
  String get recentTitle => '最近見たもの';

  @override
  String get recentEmpty => '最近のレシピがありません';

  @override
  String get recentEmptySubtitle => '見たレシピがここに表示されます';

  @override
  String get recentJustNow => 'たった今';

  @override
  String recentMinutesAgo(int count) {
    return '$count分前';
  }

  @override
  String recentHoursAgo(int count) {
    return '$count時間前';
  }

  @override
  String get recentYesterday => '昨日';

  @override
  String recentDaysAgo(int count) {
    return '$count日前';
  }

  @override
  String get importFromUrl => 'URLからインポート';

  @override
  String get importUrlHint => 'レシピURL';

  @override
  String get importUrlPlaceholder => 'https://example.com/recipe';

  @override
  String get importFetch => 'レシピを取得';

  @override
  String get importFetching => '取得中...';

  @override
  String get importPreview => 'プレビュー';

  @override
  String get importRecipeFound => 'レシピが見つかりました！';

  @override
  String get importReviewSave => '確認して保存';

  @override
  String get importEditBeforeSave => '保存前にレシピを編集できます';

  @override
  String get importSupportedSites => '対応サイト';

  @override
  String get importSupportedSitesInfo => 'ほとんどのレシピサイトに対応！';

  @override
  String get importFromScan => 'レシピをスキャン';

  @override
  String get importFromPdf => 'PDFからインポート';

  @override
  String get cookbookNew => '新しいレシピ本';

  @override
  String get cookbookNameLabel => 'レシピ本の名前';

  @override
  String get cookbookNameHint => '例：家族のレシピ';

  @override
  String get cookbookDescLabel => '説明';

  @override
  String get cookbookDescHint => 'レシピのコレクション...';

  @override
  String get cookbookAddCover => 'カバーを追加';

  @override
  String get cookbookTapToAdd => 'タップしてカバー画像を追加';

  @override
  String get cookbookDeleteTitle => 'レシピ本を削除しますか？';

  @override
  String cookbookDeleteMessage(int count) {
    return 'このレシピ本には$count件のレシピがあります。ゴミ箱に移動されます。';
  }

  @override
  String get cookbookCannotDelete => '唯一のレシピ本は削除できません';

  @override
  String get fontSizeTitle => '文字サイズ';

  @override
  String get fontSizeReset => 'デフォルトに戻す';

  @override
  String get fontSizeSmaller => '文字を小さく';

  @override
  String get fontSizeLarger => '文字を大きく';

  @override
  String get defaultCookbookName => '私のレシピ';

  @override
  String get defaultCookbookDescription => '個人のレシピコレクション';

  @override
  String get defaultShoppingListName => '買い物リスト';

  @override
  String get courseBreakfast => '朝食';

  @override
  String get courseLunch => '昼食';

  @override
  String get courseDinner => '夕食';

  @override
  String get courseAppetizer => '前菜';

  @override
  String get courseSoup => 'スープ';

  @override
  String get courseSalad => 'サラダ';

  @override
  String get courseMain => 'メインディッシュ';

  @override
  String get courseSide => 'サイドディッシュ';

  @override
  String get courseDessert => 'デザート';

  @override
  String get courseSnack => 'スナック';

  @override
  String get courseBeverage => '飲み物';

  @override
  String get categoryQuick => '簡単・時短';

  @override
  String get categoryHealthy => 'ヘルシー';

  @override
  String get categoryComfort => '家庭料理';

  @override
  String get categoryVegetarian => 'ベジタリアン';

  @override
  String get categoryVegan => 'ビーガン';

  @override
  String get categoryGlutenFree => 'グルテンフリー';

  @override
  String get categoryDairyFree => '乳製品不使用';

  @override
  String get categoryLowCarb => '低糖質';

  @override
  String get categorySpicy => '辛口';

  @override
  String get categoryFamilyFriendly => '家族向け';

  @override
  String get categoryParty => 'パーティー';

  @override
  String get categoryHoliday => 'ホリデー';

  @override
  String get categoryBbq => 'バーベキュー';

  @override
  String get categoryBaking => 'ベーキング';

  @override
  String get shoppingProduce => '野菜・果物';

  @override
  String get shoppingDairy => '乳製品・卵';

  @override
  String get shoppingMeat => '肉・鶏肉';

  @override
  String get shoppingSeafood => 'シーフード';

  @override
  String get shoppingBakery => 'ベーカリー';

  @override
  String get shoppingFrozen => '冷凍食品';

  @override
  String get shoppingPantry => '食料品';

  @override
  String get shoppingSpices => 'スパイス・調味料';

  @override
  String get shoppingBeverages => '飲み物';

  @override
  String get shoppingSnacks => 'スナック';

  @override
  String get shoppingInternational => '輸入食品';

  @override
  String get shoppingOther => 'その他';

  @override
  String get unitCup => 'カップ';

  @override
  String get unitCups => 'カップ';

  @override
  String get unitTablespoon => '大さじ';

  @override
  String get unitTablespoonAbbrev => '大さじ';

  @override
  String get unitTeaspoon => '小さじ';

  @override
  String get unitTeaspoonAbbrev => '小さじ';

  @override
  String get unitFluidOunce => '液量オンス';

  @override
  String get unitFluidOunceAbbrev => 'fl oz';

  @override
  String get unitPint => 'パイント';

  @override
  String get unitQuart => 'クォート';

  @override
  String get unitGallon => 'ガロン';

  @override
  String get unitMilliliter => 'ミリリットル';

  @override
  String get unitMilliliterAbbrev => 'ml';

  @override
  String get unitLiter => 'リットル';

  @override
  String get unitLiterAbbrev => 'L';

  @override
  String get unitOunce => 'オンス';

  @override
  String get unitOunceAbbrev => 'oz';

  @override
  String get unitPound => 'ポンド';

  @override
  String get unitPoundAbbrev => 'lb';

  @override
  String get unitGram => 'グラム';

  @override
  String get unitGramAbbrev => 'g';

  @override
  String get unitKilogram => 'キログラム';

  @override
  String get unitKilogramAbbrev => 'kg';

  @override
  String get unitPinch => 'ひとつまみ';

  @override
  String get unitDash => '少々';

  @override
  String get unitClove => '片';

  @override
  String get unitCloves => '片';

  @override
  String get unitHead => '個';

  @override
  String get unitBunch => '束';

  @override
  String get unitCan => '缶';

  @override
  String get unitPackage => '袋';

  @override
  String get unitSlice => '枚';

  @override
  String get unitSlices => '枚';

  @override
  String get unitPiece => '個';

  @override
  String get unitPieces => '個';

  @override
  String get unitWhole => '丸ごと';

  @override
  String get unitLarge => '大';

  @override
  String get unitMedium => '中';

  @override
  String get unitSmall => '小';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitInch => 'インチ';

  @override
  String get unitInches => 'インチ';

  @override
  String get unitInchAbbrev => 'in';

  @override
  String get unitCentimeter => 'センチメートル';

  @override
  String get unitCentimeterAbbrev => 'cm';

  @override
  String get unitMillimeter => 'ミリメートル';

  @override
  String get unitMillimeterAbbrev => 'mm';

  @override
  String get convertUnitsTitle => '単位を変換';

  @override
  String get convertMetricToImperial => 'メートル法 → ヤード・ポンド法';

  @override
  String get convertMetricToImperialDesc => 'ml → fl oz, g → oz, kg → lb';

  @override
  String get convertImperialToMetric => 'ヤード・ポンド法 → メートル法';

  @override
  String get convertImperialToMetricDesc => 'カップ → ml, oz → g, 小さじ → ml';

  @override
  String get convertResetToOriginal => '元に戻す';

  @override
  String get settingsRecipeLayout => 'レシピレイアウト';

  @override
  String get settingsRecipeLayoutDescription => '材料と手順の表示方法を選択';

  @override
  String get settingsRecipeDisplay => 'レシピ表示';

  @override
  String get layoutStacked => 'スタック';

  @override
  String get layoutStackedDescription => 'すべてのコンテンツをスクロールリストで表示';

  @override
  String get layoutTabbed => 'タブ';

  @override
  String get layoutTabbedDescription => '材料と手順をスワイプで切り替え';

  @override
  String get recipeSwipeHint => 'スワイプしてセクションを切り替え';

  @override
  String get recipeIngredients => '材料';

  @override
  String get recipeInstructions => '手順';

  @override
  String get dateNextWeek => '来週';

  @override
  String get timeJustNow => 'たった今';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分前',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間前',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日前',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間前',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countヶ月前',
    );
    return '$_temp0';
  }

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count年前',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count分後',
    );
    return '$_temp0';
  }

  @override
  String timeInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間後',
    );
    return '$_temp0';
  }

  @override
  String durationMinutes(int count) {
    return '$count分';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count時間',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String countRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0';
  }

  @override
  String countIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種の材料',
    );
    return '$_temp0';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countステップ',
    );
    return '$_temp0';
  }

  @override
  String countItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個',
    );
    return '$_temp0';
  }

  @override
  String countSelected(int count) {
    return '$count件選択中';
  }

  @override
  String get errorGenericTitle => 'エラー';

  @override
  String get errorGenericMessage => 'エラーが発生しました。再試行してください。';

  @override
  String get errorNetworkTitle => '接続エラー';

  @override
  String get errorNetworkMessage => 'インターネット接続を確認して再試行してください。';

  @override
  String get errorNotFoundTitle => '見つかりません';

  @override
  String get errorNotFoundMessage => '要求されたコンテンツが見つかりませんでした。';

  @override
  String get errorInvalidUrlTitle => '無効なURL';

  @override
  String get errorInvalidUrlMessage => 'http://またはhttps://で始まる有効なURLを入力してください';

  @override
  String get errorPermissionDenied => 'アクセスが拒否されました';

  @override
  String get errorStorageFull => 'ストレージが満杯です';

  @override
  String get errorFileNotFound => 'ファイルが見つかりません';

  @override
  String get errorUnsupportedFormat => 'サポートされていないファイル形式';

  @override
  String get errorParsingFailed => 'コンテンツの処理に失敗しました';

  @override
  String get errorSaveFailed => '保存に失敗しました';

  @override
  String get errorLoadFailed => '読み込みに失敗しました';

  @override
  String get errorDeleteFailed => '削除に失敗しました';

  @override
  String get errorImportFailed => 'インポートに失敗しました';

  @override
  String get errorExportFailed => 'エクスポートに失敗しました';

  @override
  String get errorCameraAccess => 'カメラにアクセスできません';

  @override
  String get errorGalleryAccess => 'ギャラリーにアクセスできません';

  @override
  String get errorTimeout => 'タイムアウト';

  @override
  String get errorServerError => 'サーバーエラー。後でもう一度お試しください。';

  @override
  String get errorNoRecipeFound => 'このページにレシピが見つかりません';

  @override
  String get errorInvalidRecipe => '無効なレシピデータ';

  @override
  String get errorDuplicateRecipe => 'このレシピはすでに存在します';

  @override
  String get validationRequired => 'このフィールドは必須です';

  @override
  String validationTooShort(int min) {
    return '$min文字以上必要です';
  }

  @override
  String validationTooLong(int max) {
    return '$max文字未満にしてください';
  }

  @override
  String get validationInvalidEmail => '有効なメールアドレスを入力してください';

  @override
  String get validationInvalidUrl => '有効なURLを入力してください';

  @override
  String get validationInvalidNumber => '有効な数値を入力してください';

  @override
  String validationMinValue(int min) {
    return '$min以上にしてください';
  }

  @override
  String validationMaxValue(int max) {
    return '$max以下にしてください';
  }

  @override
  String get photoTakePhoto => '写真を撮る';

  @override
  String get photoChooseFromGallery => 'ギャラリーから選択';

  @override
  String get photoRemoveImage => '画像を削除';

  @override
  String get shareAsText => 'テキスト';

  @override
  String get shareAsImage => '画像';

  @override
  String get shareAsFile => 'ファイルとして共有';

  @override
  String get shareQrCode => 'レシピQRコード';

  @override
  String get languageSystem => 'システムデフォルト';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get scalingOriginal => 'オリジナル';

  @override
  String get scalingHalf => '半量';

  @override
  String get scalingDouble => '2倍';

  @override
  String get scalingTriple => '3倍';

  @override
  String get scalingCustom => 'カスタム';

  @override
  String scalingServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人分',
    );
    return '$_temp0';
  }

  @override
  String get importRecipe => 'レシピをインポート';

  @override
  String get importFile => 'ファイル';

  @override
  String get importImage => '画像';

  @override
  String get importPaste => '貼り付け';

  @override
  String get importPasteUrl => 'レシピのURLを貼り付け';

  @override
  String get importOr => 'OR';

  @override
  String get importSupportsFormats => 'Paprika、Mela、JSON、ZIP形式のエクスポートに対応';

  @override
  String get importFromSocialMedia => 'SNSやウェブサイトからレシピをインポートできます。';

  @override
  String get tagsTitle => 'タグ';

  @override
  String get tagsSelect => 'タグを選択';

  @override
  String get tagsNoTags => 'タグなし';

  @override
  String get tagsCreate => 'タグを作成';

  @override
  String get tagsCreateNew => '新しいタグを作成';

  @override
  String get tagsEnterName => 'タグ名';

  @override
  String get tagsSearch => 'タグを検索...';

  @override
  String get tagsSuggested => 'おすすめのタグ';

  @override
  String get tagsRecent => '最近使用';

  @override
  String get tagsAll => 'すべてのタグ';

  @override
  String get tagVegetarian => 'ベジタリアン';

  @override
  String get tagVegan => 'ビーガン';

  @override
  String get tagGlutenFree => 'グルテンフリー';

  @override
  String get tagDairyFree => '乳製品不使用';

  @override
  String get tagNutFree => 'ナッツなし';

  @override
  String get tagLowCarb => '低糖質';

  @override
  String get tagKeto => 'ケトジェニック';

  @override
  String get tagPaleo => 'パレオ';

  @override
  String get tagWhole30 => 'Whole30';

  @override
  String get tagQuick => '時短';

  @override
  String get tagEasy => '簡単';

  @override
  String get tagHealthy => 'ヘルシー';

  @override
  String get tagComfortFood => '家庭料理';

  @override
  String get tagFamilyFriendly => '家族向け';

  @override
  String get tagKidFriendly => '子ども向け';

  @override
  String get tagMealPrep => '作り置き';

  @override
  String get tagOnePot => '一鍋';

  @override
  String get tagInstantPot => '電気圧力鍋';

  @override
  String get tagSlowCooker => 'スロークッカー';

  @override
  String get tagAirFryer => 'エアフライヤー';

  @override
  String get tagGrill => 'グリル';

  @override
  String get tagBBQ => 'バーベキュー';

  @override
  String get tagHoliday => 'ホリデー';

  @override
  String get tagParty => 'パーティー';

  @override
  String get tagBudget => '節約';

  @override
  String get tagSpicy => '辛口';

  @override
  String get tagSweet => '甘口';

  @override
  String get tagSavory => '塩味';

  @override
  String get tagLight => 'あっさり';

  @override
  String get tagHearty => 'がっつり';

  @override
  String get tagSummer => '夏';

  @override
  String get tagWinter => '冬';

  @override
  String get tagFall => '秋';

  @override
  String get tagSpring => '春';

  @override
  String get settingsImagePlaceholders => 'デフォルト画像';

  @override
  String get settingsImagePlaceholdersSubtitle => '画像がない時に表示するものを選択';

  @override
  String get settingsQuickAccessSubtitle => 'クイックアクセスを設定';

  @override
  String get settingsManageCoursesSubtitle => 'コースの追加、編集、削除';

  @override
  String get settingsManageCategoriesSubtitle => 'カテゴリの追加、編集、削除';

  @override
  String get settingsShoppingCategories => '買い物カテゴリ';

  @override
  String get settingsShoppingCategoriesSubtitle => '通路別に商品を整理';

  @override
  String get shoppingIngredientMappings => '材料マッピング';

  @override
  String shoppingPriority(int priority) {
    return '優先度：$priority';
  }

  @override
  String get shoppingAddCategory => 'カテゴリを追加';

  @override
  String get shoppingEditCategory => 'カテゴリを編集';

  @override
  String get shoppingDeleteCategory => 'カテゴリを削除しますか？';

  @override
  String shoppingDeleteCategoryMessage(String name) {
    return '「$name」を削除しますか？商品がカテゴリなしになります。';
  }

  @override
  String get shoppingCategoryName => '名前';

  @override
  String get shoppingSearchIngredients => '材料を検索...';

  @override
  String shoppingMappingsInfo(int count) {
    return 'カテゴリをタップして場所を変更。（$count件のマッピング）';
  }

  @override
  String shoppingCategoryFor(String ingredient) {
    return '「$ingredient」のカテゴリ';
  }

  @override
  String shoppingMovedTo(String ingredient, String category) {
    return '「$ingredient」を$categoryに移動しました';
  }

  @override
  String shoppingResetToDefault(String ingredient) {
    return '「$ingredient」をデフォルトにリセットしました';
  }

  @override
  String get actionReset => 'リセット';

  @override
  String shoppingMappingMoved(String ingredient, String category) {
    return '「$ingredient」を$categoryに移動しました';
  }

  @override
  String shoppingMappingReset(String ingredient) {
    return '「$ingredient」をデフォルトにリセットしました';
  }

  @override
  String get addPhoto => '写真を追加';

  @override
  String get addPhotoSubtitle => 'タップしてギャラリーまたはカメラから選択';

  @override
  String get viewAllRecipes => 'すべてのレシピを表示';

  @override
  String recipesTotal(int count) {
    return '合計$count件のレシピ';
  }

  @override
  String get coursesTitle => 'コース';

  @override
  String get categoriesTitle => 'カテゴリ';

  @override
  String get courseBrunch => 'ブランチ';

  @override
  String get courseMainDish => 'メインディッシュ';

  @override
  String get courseSideDish => 'サイドディッシュ';

  @override
  String get courseSauce => 'ソース';

  @override
  String get courseBread => 'パン';

  @override
  String get categoryBean => '豆類';

  @override
  String get categoryBread => 'パン';

  @override
  String get categoryBurritoTaco => 'ブリトー/タコ';

  @override
  String get categoryCasserole => 'キャセロール';

  @override
  String get categoryChickenSteakMeat => 'チキン/ステーキ/肉';

  @override
  String get categoryDessert => 'デザート';

  @override
  String get categoryFish => '魚';

  @override
  String get categoryFruit => '果物';

  @override
  String get categoryPasta => 'パスタ';

  @override
  String get categoryPizza => 'ピザ';

  @override
  String get categoryPork => '豚肉';

  @override
  String get categoryRice => 'ご飯';

  @override
  String get categorySandwich => 'サンドイッチ';

  @override
  String get categorySeafood => 'シーフード';

  @override
  String get categorySoup => 'スープ';

  @override
  String get categoryVegetable => '野菜';

  @override
  String get or => 'または';

  @override
  String get and => 'と';

  @override
  String get wordOf => 'の';

  @override
  String get items => '個';

  @override
  String get more => 'もっと';

  @override
  String get moreLabel => 'その他';

  @override
  String get less => '少なく';

  @override
  String get all => 'すべて';

  @override
  String get none => 'なし';

  @override
  String get other => 'その他';

  @override
  String get custom => 'カスタム';

  @override
  String get defaultValue => 'デフォルト';

  @override
  String get required => '必須';

  @override
  String get optional => '任意';

  @override
  String get photoChooseGallery => 'ギャラリーから選択';

  @override
  String get importFirstRecipe => '最初のレシピをインポート';

  @override
  String get importAllRecipes => 'すべてインポート';

  @override
  String get parseRecipe => 'レシピを解析';

  @override
  String get shareRecipe => 'レシピを共有';

  @override
  String get shareExport => 'エクスポート';

  @override
  String shareServings(int count) {
    return '$count人分';
  }

  @override
  String sharePrep(int minutes) {
    return '準備：$minutes分';
  }

  @override
  String shareCook(int minutes) {
    return '調理：$minutes分';
  }

  @override
  String get shareFromApp => 'Recipe Spellbookから共有 ✨';

  @override
  String get shareCreatingCard => 'レシピカードを作成中...';

  @override
  String shareCheckRecipe(String title) {
    return 'このレシピを見てください：$title';
  }

  @override
  String shareErrorImage(String error) {
    return '画像作成エラー：$error';
  }

  @override
  String get editItem => '商品を編集';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get selectNone => '選択解除';

  @override
  String get viewPlanner => 'プランナーを見る';

  @override
  String get planNow => '今すぐ計画';

  @override
  String get loadingText => '読み込み中...';

  @override
  String get errorText => 'エラー';

  @override
  String get errorLoadingMeals => '食事の読み込みエラー';

  @override
  String get readingImage => '画像を読み込み中...';

  @override
  String get parsingRecipe => 'レシピを処理中...';

  @override
  String get noTextInImage => '画像にテキストが見つかりません';

  @override
  String failedProcessImage(String error) {
    return '画像の処理に失敗しました：$error';
  }

  @override
  String get cookingModeExit => '調理モードを終了';

  @override
  String cookingModeStep(int current, int total) {
    return 'ステップ $current / $total';
  }

  @override
  String get cookingModePrevious => '前へ';

  @override
  String get cookingModeNext => '次へ';

  @override
  String get cookingModeFinish => '完了';

  @override
  String get cookingModeCompleted => 'レシピ完成！';

  @override
  String get cookingModeGreatJob => 'お疲れ様でした！いただきます。';

  @override
  String get mealPlanBreakfast => '朝食';

  @override
  String get mealPlanLunch => '昼食';

  @override
  String get mealPlanDinner => '夕食';

  @override
  String get mealPlanSnack => 'おやつ';

  @override
  String get mealPlanAddMeal => '食事を追加';

  @override
  String get mealPlanRemove => 'プランから削除';

  @override
  String get mealPlanNoMeals => '食事が計画されていません';

  @override
  String get mealPlanTapToAdd => '＋をタップして食事を追加';

  @override
  String get thisWeek => '今週';

  @override
  String get itemName => '商品名';

  @override
  String get addToShoppingList => '買い物リストに追加';

  @override
  String get addToList => 'リストに追加';

  @override
  String addedItemsToList(int count) {
    return 'リストに$count個追加しました';
  }

  @override
  String get scanToImport => 'スキャンしてレシピをインポート';

  @override
  String xOfY(int current, int total) {
    return '$total件中$current件';
  }

  @override
  String addItems(int count) {
    return '$count個追加';
  }

  @override
  String failedToParse(String error) {
    return '処理に失敗しました：$error';
  }

  @override
  String failedToImport(String error) {
    return 'インポートに失敗しました：$error';
  }

  @override
  String get groupBy => 'グループ化';

  @override
  String get cookbookHint => 'タップして選択 • 長押しで編集';

  @override
  String get rename => '名前変更';

  @override
  String get renameCookbook => 'レシピ本の名前を変更';

  @override
  String get seeAll => 'すべて見る';

  @override
  String get imagePlaceholders => 'デフォルト画像';

  @override
  String get imagePlaceholdersSubtitle => '画像がないときに表示するものを選択';

  @override
  String get homeScreenSection => 'ホーム画面';

  @override
  String get quickAccessSubtitle => 'クイックアクセスに表示する内容を設定';

  @override
  String get manageCoursesSubtitle => 'コースの追加、編集、削除';

  @override
  String get manageCategoriesSubtitle => 'カテゴリの追加、編集、削除';

  @override
  String get shoppingCategoriesSubtitle => '売り場ごとにアイテムを整理';

  @override
  String get syncSection => '同期';

  @override
  String get cloudSync => 'クラウド同期';

  @override
  String get comingSoon => '近日公開';

  @override
  String get resetApp => 'アプリをリセット';

  @override
  String get resetAppSubtitle => 'すべてのデータを完全に削除';

  @override
  String get trashSubtitle => '削除されたレシピ（30日間保持）';

  @override
  String get importRecipeTitle => 'レシピをインポート';

  @override
  String get importSocialMedia => 'SNSや任意のサイトからレシピをインポート。';

  @override
  String get pasteRecipeUrl => 'レシピURLを貼り付け';

  @override
  String get orDivider => 'または';

  @override
  String get fileOption => 'ファイル';

  @override
  String get imageOption => '画像';

  @override
  String get pasteOption => '貼り付け';

  @override
  String get supportedFormats => 'Paprika、Mela、JSON、ZIPに対応';

  @override
  String get pasteRecipeTitle => 'レシピを貼り付け';

  @override
  String get pasteRecipeHint => 'ここにレシピを貼り付けてください...';

  @override
  String get quickAccessHelpIntro => 'これらのバッジはレシピがここに表示される理由を示します：';

  @override
  String get quickAccessHelpMealPlan => '今日の計画';

  @override
  String get quickAccessHelpPinned => 'このレシピを固定しました';

  @override
  String get quickAccessHelpRecent => '最近見た';

  @override
  String get openCalendar => 'カレンダーを開く';

  @override
  String get editNotes => 'メモを編集';

  @override
  String get addNotesHint => 'メモを追加...';

  @override
  String get moveToAnotherDay => '別の日に移動';

  @override
  String get addToPlan => 'プランに追加';

  @override
  String importBulkQuestion(int count) {
    return '$count件のレシピをすべてインポートしますか、それとも個別に選択しますか？';
  }

  @override
  String get importingRecipes => 'レシピをインポート中...';

  @override
  String importedRecipesCount(int count) {
    return '$count件のレシピをインポートしました';
  }

  @override
  String get extractingArchive => 'アーカイブを展開中...';

  @override
  String get themeSpellbook => 'スペルブック';

  @override
  String get themeForest => 'フォレスト';

  @override
  String get themeOcean => 'オーシャン';

  @override
  String get themeSunset => 'サンセット';

  @override
  String get themeMidnight => 'ミッドナイト';

  @override
  String get themeRose => 'ローズ';

  @override
  String get colorTheme => 'カラーテーマ';

  @override
  String get colorThemeSubtitle => 'カラーパレットを選択';

  @override
  String get preview => 'プレビュー';

  @override
  String get previewPrimary => 'プライマリ';

  @override
  String get previewSecondary => 'セカンダリ';

  @override
  String get previewTertiary => 'ターシャリ';

  @override
  String get previewError => 'エラー';

  @override
  String get placeholderDescription => 'レシピやレシピ本に画像がない時に表示するものを選択。';

  @override
  String get recipePlaceholders => 'レシピ画像';

  @override
  String get cookbookPlaceholders => 'レシピ本画像';

  @override
  String get defaultImages => 'デフォルト画像';

  @override
  String get defaultImagesDescription => 'レシピとレシピ本のデフォルト画像';

  @override
  String get themeBased => 'テーマベース';

  @override
  String get themeBasedDescription => 'テーマに合ったロゴ入りグラデーション';

  @override
  String get groupBySection => '通路別';

  @override
  String get groupByRecipe => 'レシピ別';

  @override
  String get groupByUngrouped => 'グループなし';

  @override
  String get copyAsText => 'テキストとしてコピー';

  @override
  String get printList => 'リストを印刷';

  @override
  String get manageLists => 'リストを管理';

  @override
  String get newList => '新規';

  @override
  String get newShoppingList => '新しい買い物リスト';

  @override
  String get listNameHint => 'リスト名';

  @override
  String get recipeLayoutSetting => 'レイアウト';

  @override
  String get recipeLayoutSettingSubtitle => 'レシピの表示方法を選択';

  @override
  String get layoutTabbedOption => 'タブ表示';

  @override
  String get layoutStackedOption => 'スタック表示';

  @override
  String get nutrientsTitle => '栄養素';

  @override
  String get nutrientsSubtitle => '1人分の栄養情報';

  @override
  String get addNutrients => '栄養情報を追加';

  @override
  String get calculateNutrients => '材料から計算';

  @override
  String get nutrientsDisclaimer => '栄養価は目安です。';

  @override
  String get calories => 'カロリー';

  @override
  String get protein => 'タンパク質';

  @override
  String get carbohydrates => '炭水化物';

  @override
  String get fat => '脂質';

  @override
  String get fiber => '食物繊維';

  @override
  String get sugar => '糖質';

  @override
  String get sodium => 'ナトリウム';

  @override
  String get cholesterol => 'コレステロール';

  @override
  String get saturatedFat => '飽和脂肪酸';

  @override
  String get transFat => 'トランス脂肪酸';

  @override
  String get servingSize => '1人分の量';

  @override
  String get perServing => '1人分あたり';

  @override
  String get calculatingNutrients => '栄養素を計算中...';

  @override
  String get nutrientsCalculated => '栄養素を計算しました';

  @override
  String nutrientsFailed(String error) {
    return '栄養素の計算に失敗しました：$error';
  }

  @override
  String get premiumFeature => 'プレミアム機能';

  @override
  String get exportCurrentCookbook => '現在のレシピ本をエクスポート';

  @override
  String get exporting => 'エクスポート中...';

  @override
  String get exportAllCookbooks => 'すべてのレシピ本をエクスポート';

  @override
  String get importing => 'インポート中...';

  @override
  String get importFromJson => 'JSONからインポート';

  @override
  String get importFromJsonSubtitle => 'バックアップファイルを選択';

  @override
  String get aboutDescription => '美味しい食事を整理、計画、調理するための魔法のパートナー。';

  @override
  String get madeWithLove => '世界中の料理好きに❤️を込めて';

  @override
  String get resetAppWarning => 'すべてのレシピ、食事プラン、買い物リスト、設定が完全に削除されます。';

  @override
  String get actionContinue => '続ける';

  @override
  String get finalConfirmation => '最終確認';

  @override
  String get typeDeleteToConfirm => '削除と入力して確認';

  @override
  String get typeDeleteHint => '削除';

  @override
  String get resetScopeLocal => 'ローカルデータ';

  @override
  String get resetScopeCloud => 'クラウドデータ';

  @override
  String get resetScopeAll => 'すべてのデータと設定';

  @override
  String get resetEverything => 'すべてリセット';

  @override
  String get resettingApp => 'リセット中...';

  @override
  String get appResetSuccess => 'アプリをリセットしました';

  @override
  String get resetFailed => 'リセットに失敗しました';

  @override
  String get successAdded => '正常に追加しました';

  @override
  String get selectToday => '今日を選択';

  @override
  String get selectTomorrow => '明日を選択';

  @override
  String get addedManually => '手動で追加';

  @override
  String get unknownRecipe => '不明なレシピ';

  @override
  String get shoppingListEmpty => '買い物リストが空です';

  @override
  String get shoppingListEmptyHint => '商品を追加するかレシピからインポートしてください';

  @override
  String get settingsKitchenBuddyActive => 'キッチンバディは料理の準備ができています！';

  @override
  String get shoppingCheckAll => 'すべてチェック';

  @override
  String get shoppingUncheckAll => 'チェックを外す';

  @override
  String get shoppingManageLists => 'リストを管理';

  @override
  String get shoppingNewList => '新しい買い物リスト';

  @override
  String get shoppingListName => 'リスト名';

  @override
  String get shoppingLists => '買い物リスト';

  @override
  String get shoppingRenameList => 'リスト名を変更';

  @override
  String get shoppingDeleteList => 'リストを削除しますか？';

  @override
  String get categoryProduce => '野菜・果物';

  @override
  String get categoryDairy => '乳製品';

  @override
  String get categoryMeat => '肉類';

  @override
  String get categoryBakery => 'ベーカリー';

  @override
  String get categoryFrozen => '冷凍食品';

  @override
  String get categoryBeverages => '飲み物';

  @override
  String get categoryPantry => '食料品';

  @override
  String get categorySpices => 'スパイス';

  @override
  String get categoryInternational => '輸入食品';

  @override
  String get categorySnacks => 'スナック';

  @override
  String get categoryOther => 'その他';

  @override
  String get from => 'から';

  @override
  String get deleted => '削除済み';

  @override
  String get currently => '現在';

  @override
  String get autoDetect => '自動検出';

  @override
  String get category => 'カテゴリ';

  @override
  String get actionNew => '新規';

  @override
  String get actionCreate => '作成';

  @override
  String get tagsAdd => 'タグを追加';

  @override
  String get tagsSearchOrCreate => 'タグを検索または作成...';

  @override
  String get tagsNoResults => 'タグが見つかりません';

  @override
  String get color => 'カラー';

  @override
  String get icon => 'アイコン';

  @override
  String get nutritionTitle => '栄養価';

  @override
  String get nutritionEmpty => '栄養データがありません';

  @override
  String get nutritionEmptyHint => 'レシピを編集して材料から栄養素を計算してください';

  @override
  String get scaled => 'スケール済み';

  @override
  String get nutritionCalculate => '栄養素を計算';

  @override
  String get nutritionCalculating => '計算中...';

  @override
  String get nutritionMatchingIngredients => 'USDAデータベースと材料を照合中';

  @override
  String get nutritionCalculationFailed => '栄養素の計算に失敗しました';

  @override
  String get nutritionDisclaimer => '栄養価はUSDAデータに基づく目安です。';

  @override
  String get nutritionPerServing => '1人分あたり';

  @override
  String nutritionServings(int count) {
    return '$count人分';
  }

  @override
  String get nutritionIngredientBreakdown => '材料別内訳';

  @override
  String get nutritionIngredientsMatched => '照合済み材料';

  @override
  String nutritionMatchedCount(int matched, int total) {
    return '$total件中$matched件照合済み';
  }

  @override
  String nutritionUncertainCount(int count) {
    return '$count件を確認';
  }

  @override
  String get nutritionUncertain => '照合を確認';

  @override
  String get nutritionNotFound => '照合なし：タップして検索';

  @override
  String get nutritionRecalculate => '再計算';

  @override
  String get nutritionOverwriteTitle => '栄養データを上書きしますか？';

  @override
  String get nutritionOverwriteMessage => 'このレシピにはすでに栄養データがあります。再計算しますか？';

  @override
  String get nutritionCalculated => '栄養素の計算が完了しました';

  @override
  String get nutritionSave => '栄養素を保存';

  @override
  String get nutritionSelectFood => 'USDA食品を選択';

  @override
  String get nutritionSearchFood => '食品を検索...';

  @override
  String get nutritionNoResults => '結果なし';

  @override
  String get nutritionCalories => 'カロリー';

  @override
  String get nutritionProtein => 'タンパク質';

  @override
  String get nutritionCarbs => '炭水化物';

  @override
  String get nutritionFat => '総脂質';

  @override
  String get nutritionSaturatedFat => '飽和脂肪酸';

  @override
  String get nutritionTransFat => 'トランス脂肪酸';

  @override
  String get nutritionFiber => '食物繊維';

  @override
  String get nutritionSugar => '糖類';

  @override
  String get nutritionCholesterol => 'コレステロール';

  @override
  String get nutritionSodium => 'ナトリウム';

  @override
  String get nutritionPotassium => 'カリウム';

  @override
  String get nutritionCalcium => 'カルシウム';

  @override
  String get nutritionIron => '鉄分';

  @override
  String get nutritionVitaminA => 'ビタミンA';

  @override
  String get nutritionVitaminC => 'ビタミンC';

  @override
  String get nutritionVitaminD => 'ビタミンD';

  @override
  String get layoutInfoText => '栄養データは両方のレイアウトで表示されます。';

  @override
  String get settingsManageTagsSubtitle => 'タグの作成と整理';

  @override
  String get nutritionTotal => '合計';

  @override
  String get nutritionAutoCalculate => '自動計算';

  @override
  String get nutritionManualEntry => '手動入力';

  @override
  String get nutritionManualEntryTitle => '既知の値を入力';

  @override
  String get nutritionManualEntryDescription => '正確な値がわかっている場合は、ここに入力してください。';

  @override
  String get nutritionMainNutrients => '主要栄養素';

  @override
  String get nutritionOtherNutrients => 'その他の栄養素';

  @override
  String get nutritionEnterAtLeastOne => 'カロリーまたは少なくとも1つのマクロ栄養素を入力してください';

  @override
  String get nutritionHowToFix => '修正方法';

  @override
  String get nutritionHowToImproveAccuracy => '精度を上げる方法';

  @override
  String get nutritionEditIngredient => '材料を編集';

  @override
  String get nutritionSearchUsda => 'USDAを検索';

  @override
  String get nutritionEnterManually => '手動で入力';

  @override
  String get nutritionManualIngredientHint => 'この材料の栄養値を入力してください。';

  @override
  String get nutritionApplyManual => '手動値を適用';

  @override
  String get nutritionTotalRecipe => 'レシピ全体の栄養価';

  @override
  String get nutritionMatchRate => '照合率';

  @override
  String get allergySettingsTitle => 'アレルギー設定';

  @override
  String get allergyInfoText => 'アレルゲンを選択してください。Recipe Spellbookがレシピに含まれる場合に警告します。';

  @override
  String allergySelectedCount(int count) {
    return '$count個のアレルゲンを選択中';
  }

  @override
  String get allergySelectAll => 'すべて選択';

  @override
  String get allergyClearAll => 'すべてクリア';

  @override
  String get allergyMajorTitle => '主要アレルゲン';

  @override
  String get allergyMajorSubtitle => 'FDA認定の食品アレルゲン';

  @override
  String get allergyAdditionalTitle => '追加アレルゲン';

  @override
  String get allergyAdditionalSubtitle => 'その他の一般的な食物過敏症';

  @override
  String get allergyWillWarn => 'このアレルゲンについて警告されます';

  @override
  String get allergyWarningTitle => '⚠️ アレルギー警告';

  @override
  String get allergyWarningTitlePossible => '⚠️ アレルゲンの可能性';

  @override
  String get allergyContains => '含む：';

  @override
  String get allergyMayContain => '含む可能性：';

  @override
  String get allergyContainsAllergens => 'アレルゲンを含む';

  @override
  String get allergyManageSettings => 'アレルギー設定を管理';

  @override
  String get allergyDetailsTitle => 'アレルゲン詳細';

  @override
  String get settingsAllergies => 'アレルギー';

  @override
  String get settingsAllergiesSubtitle => 'アレルゲン警告を設定';

  @override
  String get allergenMilk => '乳・乳製品';

  @override
  String get allergenEggs => '卵';

  @override
  String get allergenFish => '魚';

  @override
  String get allergenShellfish => '甲殻類';

  @override
  String get allergenTreeNuts => '木の実';

  @override
  String get allergenPeanuts => 'ピーナッツ';

  @override
  String get allergenWheat => '小麦・グルテン';

  @override
  String get allergenSoy => '大豆';

  @override
  String get allergenSesame => 'ごま';

  @override
  String get allergenMustard => 'マスタード';

  @override
  String get allergenCelery => 'セロリ';

  @override
  String get allergenLupin => 'ルパン豆';

  @override
  String get allergenMollusks => '軟体動物';

  @override
  String get allergenSulfites => '亜硫酸塩';

  @override
  String get allergenCorn => 'とうもろこし';

  @override
  String get allergenNightshades => 'ナス科';

  @override
  String get nutritionCopyFromAuto => '自動計算からコピー';

  @override
  String get nutritionEstimatedDisclaimer => 'USDAデータに基づく推定値';

  @override
  String get actionDiscard => '破棄';

  @override
  String get unsavedChangesTitle => '保存されていない変更';

  @override
  String get unsavedChangesMessage => '保存されていない変更があります。保存しますか？';

  @override
  String get tagsEmptyTitle => 'タグなし';

  @override
  String get tagsEmptySubtitle => 'タグを作成してレシピを整理しましょう。';

  @override
  String get tagsLoadDefaults => 'デフォルトタグを読み込む';

  @override
  String get tagsAddNew => 'タグを追加';

  @override
  String get tagsEdit => 'タグを編集';

  @override
  String get tagsDelete => 'タグを削除';

  @override
  String tagsDeleteConfirm(String name) {
    return '「$name」を削除してもよろしいですか？';
  }

  @override
  String get tagsNameLabel => 'タグ名';

  @override
  String get tagsIconLabel => 'アイコン（絵文字）';

  @override
  String get tagsColorLabel => 'カラー';

  @override
  String get settingsKitchenBuddyEnabled => 'コインを集めて相棒を着せ替えしよう！';

  @override
  String get settingsRecipeLayoutSubtitle => 'レシピ表示のカスタマイズ';

  @override
  String get shareLink => 'リンク';

  @override
  String get shareDocument => 'PDF';

  @override
  String get sharePrint => '印刷';

  @override
  String get shareLinkDescription => 'リンクを共有して他の人がこのレシピを見られるようにします。';

  @override
  String get shareLinkNote => '受信者はRecipe Spellbookが必要か、ウェブで閲覧できます。';

  @override
  String get shareCreatingDocument => 'ドキュメントを作成中...';

  @override
  String get editLayoutTitle => '編集レイアウト';

  @override
  String get editLayoutStacked => 'スタック';

  @override
  String get editLayoutTabbed => 'タブ';

  @override
  String get editLayoutStackedDesc => 'すべてのセクションをスクロールビューで';

  @override
  String get editLayoutTabbedDesc => '詳細、材料、手順を別々のタブで';

  @override
  String get tabDetails => '詳細';

  @override
  String get tabIngredients => '材料';

  @override
  String get tabInstructions => '手順';

  @override
  String get stepImageAdd => '画像を追加';

  @override
  String get stepImageChange => '画像を変更';

  @override
  String get stepImageRemove => '画像を削除';

  @override
  String get stepTimer => 'タイマー';

  @override
  String stepTimerMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get recipeAddToCookbook => 'レシピ本に追加';

  @override
  String get recipeMoveToTrash => 'ゴミ箱に移動';

  @override
  String get tagsEmpty => 'タグなし';

  @override
  String get nutritionPerServingLabel => '1人分あたり';

  @override
  String get nutritionTotalLabel => 'レシピ全体';

  @override
  String get trendingRecipes => '人気レシピ';

  @override
  String get addShortcut => 'Recipe Spellbookのショートカットを追加';

  @override
  String get addShortcutSubtitle => 'ジェスチャーでレシピをインポート';

  @override
  String get importGuides => 'インポートガイドを読む';

  @override
  String get useOnDesktop => 'パソコンでRecipe Spellbookを使用';

  @override
  String get inviteFriends => '友だちを招待';

  @override
  String get inviteFriendsTitle => 'Recipe Spellbookをシェア';

  @override
  String get inviteFriendsSubtitle => '友だちや家族を一緒に料理に招待しましょう！';

  @override
  String get shareApp => 'アプリをシェア';

  @override
  String get maybeLater => '後で';

  @override
  String get createAccount => 'アカウントを作成';

  @override
  String get upgradeToPremium => 'プレミアムにアップグレード';

  @override
  String get premiumSubtitle => '同期、無制限レシピなどをアンロック';

  @override
  String get leaderboards => 'ランキング';

  @override
  String get achievements => '実績';

  @override
  String get cookingStats => '調理統計';

  @override
  String get stepByStepGuides => 'ステップバイステップガイド';

  @override
  String get importGuidesSubtitle => 'お気に入りのアプリとサイトからのインポート方法を学ぶ';

  @override
  String get importFromOtherApps => '他のアプリからインポート';

  @override
  String get orderOnline => 'オンラインで注文';

  @override
  String get helpTitle => 'ヘルプ';

  @override
  String get navMenu => 'メニュー';

  @override
  String get mealPlanTitle => '私の食事プラン';

  @override
  String get noRecipesYet => 'レシピがありません';

  @override
  String get breakfast => '朝食';

  @override
  String get lunch => '昼食';

  @override
  String get dinner => '夕食';

  @override
  String get snack => 'おやつ';

  @override
  String get allergenGluten => 'グルテン';

  @override
  String get allergenChocolate => 'チョコレート・カカオ';

  @override
  String get allergenCaffeine => 'カフェイン';

  @override
  String get allergenAlcohol => 'アルコール';

  @override
  String get allergenCitrus => '柑橘類';

  @override
  String get allergenStoneFruits => '核果類';

  @override
  String get allergenCoconut => 'ココナッツ';

  @override
  String get allergenGarlic => 'にんにく';

  @override
  String get allergenOnion => 'たまねぎ';

  @override
  String get allergenMushrooms => 'キノコ';

  @override
  String get allergenAvocado => 'アボカド';

  @override
  String get allergenBanana => 'バナナ';

  @override
  String get allergenKiwi => 'キウイ';

  @override
  String get allergenLatexFoods => 'ラテックス交差反応';

  @override
  String get allergenFodmap => '高FODMAP';

  @override
  String get allergenHistamine => '高ヒスタミン';

  @override
  String get allergenSalicylates => 'サリチル酸塩';

  @override
  String get allergenMsg => 'うま味調味料（MSG）';

  @override
  String get allergenRedMeat => '赤身肉（アルファガル）';

  @override
  String get allergenGelatin => 'ゼラチン';

  @override
  String get allergyWarningContains => '含む';

  @override
  String get allergyDismissForRecipe => 'このレシピでは非表示';

  @override
  String get allergyDismissUndo => '元に戻す';

  @override
  String get allergyWarningDismissed => 'このレシピの警告を非表示にしました';

  @override
  String get scaleCustom => 'カスタム';

  @override
  String get scaleCustomTitle => 'カスタム倍率';

  @override
  String get scaleCustomHint => '数値を入力（例：¾は0.75、2½は2.5）';

  @override
  String get scaleApply => '適用';

  @override
  String get addStep => 'ステップを追加';

  @override
  String get noInstructionsYet => '手順がありません';

  @override
  String get addFirstStep => '最初のステップを追加';

  @override
  String get enterInstruction => '手順を入力...';

  @override
  String get addStepImage => 'ステップに画像を追加';

  @override
  String get removeStep => 'ステップを削除';

  @override
  String get plannerNoMeals => '食事が計画されていません';

  @override
  String get plannerAddMealHint => '＋をタップして食事を追加';

  @override
  String plannerMealAdded(String recipe, String mealType) {
    return '$mealTypeに$recipeを追加しました';
  }

  @override
  String get plannerShareMealPlan => '食事プランを共有';

  @override
  String get plannerAddWeekToShopping => '今週を買い物リストに追加';

  @override
  String get plannerClearWeek => '今週をクリア';

  @override
  String get plannerClearWeekConfirm => '今週の計画された食事がすべて削除されます。';

  @override
  String get plannerWeekCleared => '今週をクリアしました';

  @override
  String get plannerGoToToday => '今日に移動';

  @override
  String get plannerAddAnother => '別の食事を追加';

  @override
  String get plannerSearchRecipes => 'レシピを検索...';

  @override
  String get mealTypeBreakfast => '朝食';

  @override
  String get mealTypeLunch => '昼食';

  @override
  String get mealTypeDinner => '夕食';

  @override
  String get mealTypeSnack => 'おやつ';

  @override
  String shoppingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個',
    );
    return '$_temp0';
  }

  @override
  String get shoppingBySection => '通路別';

  @override
  String get shoppingByRecipe => 'レシピ別';

  @override
  String get shoppingUngrouped => 'グループなし';

  @override
  String get shoppingOrderOnline => 'オンラインで注文';

  @override
  String get shoppingEditItem => '商品を編集';

  @override
  String get shoppingItemName => '商品名';

  @override
  String get shoppingSelectCategory => 'カテゴリを選択';

  @override
  String get shoppingAddedManually => '手動で追加';

  @override
  String get shoppingEmptyList => 'リストが空です';

  @override
  String get shoppingEmptyHint => '＋をタップして商品を追加';

  @override
  String get shoppingAddHint => 'Enterで追加、次を入力';

  @override
  String get categoryDeli => '惣菜・デリ';

  @override
  String get categoryBreakfast => '朝食・シリアル';

  @override
  String get categoryCanned => '缶詰・スープ';

  @override
  String get categoryCondiments => '調味料・ソース・スパイス';

  @override
  String get categoryAlcohol => 'ビール・ワイン・酒類';

  @override
  String get categoryBaby => 'ベビー用品';

  @override
  String get categoryBeauty => '美容・パーソナルケア';

  @override
  String get categoryHousehold => '日用品';

  @override
  String get categoryPet => 'ペット用品';

  @override
  String importFromPlatform(String platform) {
    return '$platformからインポート';
  }

  @override
  String importFromApp(String app) {
    return '$appからインポート';
  }

  @override
  String get helpAddingRecipes => 'レシピの追加';

  @override
  String get helpAddingRecipesDesc => '任意のレシピ本で＋をタップしてレシピを追加。';

  @override
  String get helpImporting => 'アプリからのインポート';

  @override
  String get helpImportingDesc => 'Instagram、TikTok、またはウェブサイトからレシピを共有。';

  @override
  String get helpMealPlanning => '食事計画';

  @override
  String get helpMealPlanningDesc => 'プランナータブをタップして週の食事を計画。';

  @override
  String get helpShopping => '買い物リスト';

  @override
  String get helpShoppingDesc => 'リストに材料を追加。商品は通路別に整理されます。';

  @override
  String get helpSyncing => '同期';

  @override
  String get helpSyncingDesc => 'クラウド同期は近日公開！';

  @override
  String get helpContactUs => 'お問い合わせ';

  @override
  String get helpContactUsDesc => 'ご質問はsupport@recipespellbook.appまで。';

  @override
  String get navCommunity => 'コミュニティ';

  @override
  String get navMore => 'その他';

  @override
  String get navComingSoon => '近日公開';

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
  String get sidebarLibrary => 'ライブラリ';

  @override
  String get sidebarPlan => '計画';

  @override
  String get sidebarDiscover => '発見';

  @override
  String get sidebarAllRecipes => 'すべてのレシピ';

  @override
  String get sidebarCollapse => 'サイドバーを折りたたむ';

  @override
  String get sidebarExpand => 'サイドバーを展開';

  @override
  String get sidebarSwitchCookbook => 'レシピ本を切り替え';

  @override
  String get sidebarManageCookbooks => 'レシピ本を管理';

  @override
  String get sidebarSignInToSync => 'サインインして同期';

  @override
  String get syncStatusJustNow => 'たった今同期しました';

  @override
  String syncStatusMinutes(int minutes) {
    return '$minutes分前に同期';
  }

  @override
  String syncStatusHours(int hours) {
    return '$hours時間前に同期';
  }

  @override
  String get syncStatusLocal => 'このデバイスに保存';

  @override
  String get paletteHint => 'レシピやコマンドを検索…';

  @override
  String get paletteSectionRecent => '最近';

  @override
  String get paletteSectionGoTo => '移動';

  @override
  String get paletteSectionActions => '操作';

  @override
  String get paletteSectionRecipes => 'レシピ';

  @override
  String get paletteImportSubtitle => 'リンク、写真、ファイルから';

  @override
  String get paletteAdvancedSearch => 'フィルターで検索';

  @override
  String get paletteToggleTheme => 'ライト / ダークを切り替え';

  @override
  String get paletteAppearance => '外観';

  @override
  String paletteSearchAll(String query) {
    return 'すべてのレシピから「$query」を検索';
  }

  @override
  String get paletteNoMatches => '一致する項目はありません';

  @override
  String get paletteNavigateHint => '移動';

  @override
  String get paletteOpenHint => '開く';

  @override
  String get shortcutsTitle => 'キーボードショートカット';

  @override
  String get shortcutsGeneral => '一般';

  @override
  String get shortcutsNavigation => 'ナビゲーション';

  @override
  String get shortcutsRecipes => 'レシピ';

  @override
  String get shortcutsShopping => '買い物';

  @override
  String get shortcutsEditor => 'エディター';

  @override
  String get shortcutCommandPalette => 'コマンドパレット';

  @override
  String get shortcutNewRecipe => '新しいレシピ';

  @override
  String get shortcutToggleSidebar => 'サイドバーの表示切り替え';

  @override
  String get shortcutGoBack => '戻る';

  @override
  String get shortcutDismiss => '閉じる';

  @override
  String get shortcutMoveSelection => '選択を移動';

  @override
  String get shortcutOpenRecipe => 'レシピを開く';

  @override
  String get shortcutAddToSelection => '選択に追加';

  @override
  String get shortcutRangeSelect => '範囲を選択';

  @override
  String get shortcutClick => 'クリック';

  @override
  String get shortcutTrash => 'ゴミ箱に移動';

  @override
  String get shortcutAddItem => 'アイテムを追加';

  @override
  String get shortcutToggleItem => 'アイテムにチェック';

  @override
  String get shortcutSaveRecipe => 'レシピを保存';

  @override
  String get windowMinimize => '最小化';

  @override
  String get windowMaximize => '最大化';

  @override
  String get windowRestore => '元のサイズに戻す';

  @override
  String get windowClose => '閉じる';

  @override
  String selectionCount(int count) {
    return '$count件選択中';
  }

  @override
  String get selectionClear => '選択を解除';

  @override
  String get selectAction => '選択';

  @override
  String get homeGreetingMorning => 'おはようございます';

  @override
  String get homeGreetingAfternoon => 'こんにちは';

  @override
  String get homeGreetingEvening => 'こんばんは';

  @override
  String get homeNextSevenDays => '今後7日間';

  @override
  String get homeOpenList => 'リストを開く';

  @override
  String get homeAllCaughtUp => '買い物はすべて完了';

  @override
  String homeToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '買うもの$count件',
    );
    return '$_temp0';
  }

  @override
  String homeAndMore(int count) {
    return 'ほか$count件';
  }

  @override
  String get homeNothingPlanned => '予定なし';

  @override
  String get homePlanAMeal => '食事を計画';

  @override
  String get homeJumpBackIn => '続きから';

  @override
  String shoppingAddNamed(String name) {
    return '「$name」を追加';
  }

  @override
  String get shoppingUncheck => 'リストに戻す';

  @override
  String cookbooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count冊のレシピ本',
    );
    return '$_temp0';
  }

  @override
  String get detailChooseRecipe => 'レシピを選択';

  @override
  String get detailChooseRecipeHint => 'リストからレシピを選ぶと、ここに表示されます。';

  @override
  String get mealPlanButton => '食事プラン';

  @override
  String get groceriesButton => '買い物';

  @override
  String get shareButton => '共有';

  @override
  String get scaleRecipeButton => 'スケール';

  @override
  String get convertUnitsButton => '単位変換';

  @override
  String get allergyDismissTooltip => '警告を非表示';

  @override
  String get allergyDisablePrompt => 'このレシピの警告を永久に無効にしますか？';

  @override
  String get allergyDisabledForRecipe => 'このレシピの警告を無効にしました';

  @override
  String get allergyRestoreWarnings => '警告を復元';

  @override
  String get recipeDuplicated => 'レシピを複製しました';

  @override
  String get recipeDeleted => 'レシピをゴミ箱に移動しました';

  @override
  String get deleteRecipeTitle => 'レシピを削除';

  @override
  String get deleteRecipeConfirm => 'このレシピを削除してもよろしいですか？ゴミ箱に移動されます。';

  @override
  String get addToShoppingListTitle => '買い物リストに追加';

  @override
  String get viewList => 'リストを見る';

  @override
  String get selectItems => '商品を選択';

  @override
  String addToListCount(int count) {
    return '$count個追加';
  }

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get save => '保存';

  @override
  String get restore => '復元';

  @override
  String get unselectAll => '選択解除';

  @override
  String get deleteStep => 'ステップを削除';

  @override
  String get deleteSteps => 'ステップを削除';

  @override
  String get deleteStepConfirm => 'このステップを削除しますか？';

  @override
  String deleteStepsConfirm(int count) {
    return '$countステップを削除しますか？';
  }

  @override
  String stepSelected(int count) {
    return '$count件選択';
  }

  @override
  String get selectAllSteps => 'すべて選択';

  @override
  String get gradientBased => 'グラデーションベース';

  @override
  String get gradientBasedDescription => 'テーマのカラーグラデーション';

  @override
  String get startCooking => '調理を始める';

  @override
  String get fontSizeLabel => '文字サイズ';

  @override
  String get krogerLoginDenied => 'Krogerログインが拒否されました。';

  @override
  String get krogerNoAuthCode => 'Krogerから認証コードが受信されませんでした。';

  @override
  String get krogerConnected => 'Krogerに接続しました！カートに直接商品を送れます。';

  @override
  String get krogerConnectFailed => 'Krogerへの接続に失敗しました。';

  @override
  String get krogerConnecting => 'Krogerに接続中…';

  @override
  String get krogerExchanging => '認証を交換中...';

  @override
  String get krogerConnectedTitle => '接続しました！';

  @override
  String get krogerConnectionFailed => '接続に失敗しました';

  @override
  String get goToShoppingList => '買い物リストへ';

  @override
  String get tryAgain => '再試行';

  @override
  String get scannerCameraError => 'カメラまたはバーコードリーダーを起動できませんでした。';

  @override
  String get scannerCameraDenied => 'スキャンするには、端末の設定で Recipe Spellbook のカメラへのアクセスを許可してください。';

  @override
  String get skipForNow => '今はスキップ';

  @override
  String get skipDuplicates => '重複をスキップ';

  @override
  String get deselectAll => '選択解除';

  @override
  String get duplicate => '複製';

  @override
  String recipesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0をインポートしました';
  }

  @override
  String importCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0をインポート';
  }

  @override
  String get importSelectRecipes => 'インポートするレシピを選択';

  @override
  String importRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0が見つかりました';
  }

  @override
  String importDuplicatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
    );
    return '重複 $_temp0';
  }

  @override
  String get importCheckingDuplicates => '重複を確認中...';

  @override
  String importMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の手順',
    );
    return 'あと$_temp0';
  }

  @override
  String get importRenameRecipe => 'レシピ名を変更';

  @override
  String get importNeedsReview => '一部が正しく読み取れていない可能性があります。インポート後に材料と手順を確認してください。';

  @override
  String importingCount(int current, int total) {
    return '$total件中$current件をインポート中...';
  }

  @override
  String get importStopping => '停止中...';

  @override
  String importStoppedCount(int imported, int total) {
    return '$total件中$imported件のレシピをインポートしました';
  }

  @override
  String importSomeFailed(int imported, int failed) {
    return '$imported件をインポート、$failed件が失敗';
  }

  @override
  String importImagesNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の画像',
    );
    return '$_temp0を保存できませんでした';
  }

  @override
  String importEntriesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の項目',
    );
    return '材料も手順もない$_temp0を除外しました';
  }

  @override
  String get importNothingToImport => 'レシピが見つかりません。インポートできる材料や手順がありません。';

  @override
  String get importNoRecipeAtLink => 'そのリンクにはレシピが見つかりませんでした。';

  @override
  String get importNoRecipeInText => 'そのテキストにはレシピが見つかりませんでした。材料か手順が必要です。';

  @override
  String get importNoRecipeInFile => 'そのファイルにはレシピが見つかりませんでした。';

  @override
  String get importFileUnreadable => 'そのファイルを読み込めませんでした。';

  @override
  String get importPdfMobileOnly => 'PDFはモバイルアプリでのみ読み取れます。この端末では、レシピのテキストをコピーしてテキストとして貼り付けてください。';

  @override
  String get importPdfScanMobileOnly => 'このPDFはスキャン（ページの画像）なので、モバイルアプリでしか読み取れません。この端末ではレシピの文章をコピーして「テキストを貼り付け」を使ってください。';

  @override
  String get importPhotoMobileOnly => '写真はモバイルアプリでのみ読み取れます。';

  @override
  String get scanProductNoRecipe => 'この商品には、レシピとして保存できる材料も栄養成分もありません。';

  @override
  String get productNotFound => '商品が見つかりません';

  @override
  String barcodeNotFound(String barcode) {
    return 'バーコードの商品が見つかりません：\n$barcode';
  }

  @override
  String get manualEntryHint => '商品名を手動で入力できます。';

  @override
  String get productLookupFailed => '商品を検索できませんでした';

  @override
  String get productLookupFailedHint => '商品データベースから応答がありませんでした。接続を確認してもう一度お試しいただくか、商品名を入力してください。';

  @override
  String get scanAgain => '再スキャン';

  @override
  String get enterManually => '手動で入力';

  @override
  String get enterProductName => '商品名を入力';

  @override
  String get productName => '商品名';

  @override
  String get scanBarcode => 'バーコードをスキャン';

  @override
  String get lookingUpProduct => '商品を検索中...';

  @override
  String get pointCameraBarcode => 'カメラをバーコードに向けてください';

  @override
  String get unknownProduct => '不明な商品';

  @override
  String get nutritionPer100g => '栄養価（100gあたり）';

  @override
  String get findRecipesWithThis => 'これを使ったレシピを探す';

  @override
  String get scanAnother => '別のものをスキャン';

  @override
  String get exportFormat => 'エクスポート形式';

  @override
  String get gotIt => 'わかりました';

  @override
  String get calendar => 'カレンダー';

  @override
  String get today => '今日';

  @override
  String get shareMealPlan => '食事プランを共有';

  @override
  String get addWeekToShoppingList => '今週をリストに追加';

  @override
  String get clearThisWeek => '今週をクリアしますか？';

  @override
  String get clearWeekWarning => '今週の計画された食事がすべて削除されます。';

  @override
  String get goToToday => '今日に移動';

  @override
  String get addAnotherMeal => '別の食事を追加';

  @override
  String get meal => '食事';

  @override
  String get noMealsPlanned => '食事が計画されていません';

  @override
  String get tapToAddMeal => '＋をタップして追加';

  @override
  String get addMeal => '食事を追加';

  @override
  String addToDay(String dayName) {
    return '$dayNameに追加';
  }

  @override
  String get searchRecipes => 'レシピを検索...';

  @override
  String get noRecipesFound => 'レシピが見つかりません';

  @override
  String get exitShoppingListGenerator => 'リストジェネレーターを終了しますか？';

  @override
  String get actionExit => '終了';

  @override
  String get shoppingListGenerator => '買い物リストジェネレーター';

  @override
  String reviewAndAdd(int count) {
    return '確認して追加（$count個）';
  }

  @override
  String addItemsToList(int count) {
    return 'リストに$count個追加';
  }

  @override
  String addedItemsToShoppingList(int count) {
    return '買い物リストに$count個追加しました';
  }

  @override
  String get createNewList => '新しいリストを作成';

  @override
  String get listName => 'リスト名';

  @override
  String get manage => '管理';

  @override
  String get myPantry => '私のパントリー';

  @override
  String get itemsAlwaysOnHand => '常に手元にある商品';

  @override
  String get whatToDelete => '何を削除しますか？';

  @override
  String get localData => 'ローカルデータ';

  @override
  String get localDataDesc => 'このデバイスのレシピ、レシピ本、食事プラン、買い物リスト';

  @override
  String get allData => 'すべてのデータ';

  @override
  String get allDataDesc => 'ローカルデータ、クラウドデータ、アカウントを含むすべてを完全に削除します。まっさらな状態からやり直します。';

  @override
  String get allDataWarningTitle => 'すべてが削除されます';

  @override
  String get allDataWarningCloudData => 'クラウドに同期されたすべてのレシピ、クックブック、食事プラン';

  @override
  String get allDataWarningLocalData => 'このデバイスのすべてのローカルデータ';

  @override
  String get allDataWarningAccount => 'あなたのアカウント（サブスクはサインイン時に自動復元）';

  @override
  String get allDataWarningSettings => 'すべてのアプリ設定と環境設定';

  @override
  String get allDataIUnderstand => 'すべてのデータが永久に削除されることを理解しています';

  @override
  String get allDataNoUndo => 'この操作は取り消せないことを理解しています';

  @override
  String get localNoCloudWarning => 'クラウド同期を利用していないため、復元できるバックアップはありません';

  @override
  String permanentDeleteWarning(String scope) {
    return '$scopeが完全に削除されます。この操作は取り消せません。';
  }

  @override
  String get dataResetComplete => 'データをリセットしました';

  @override
  String get noThanks => 'いいえ、結構です';

  @override
  String importFailed(String error) {
    return 'インポートに失敗しました：$error';
  }

  @override
  String get yesAddThem => 'はい、追加する';

  @override
  String get nutritionDisplay => '栄養表示';

  @override
  String get nutritionDisplaySubtitle => 'グラフスタイル、表示する栄養素';

  @override
  String get storeIntegrations => 'ストア連携';

  @override
  String get instacart => 'Instacart';

  @override
  String get kroger => 'Kroger';

  @override
  String get connected => '接続済み';

  @override
  String get setCustomApiKey => 'カスタムAPIキーを設定';

  @override
  String get useOwnInstacartKey => '独自のInstacart Connectキーを使用';

  @override
  String get instacartApiKey => 'Instacart APIキー';

  @override
  String get resetToDefaultKey => 'デフォルトキーにリセット';

  @override
  String get removeCustomKey => 'カスタムキーを削除';

  @override
  String get signInToKroger => 'Krogerにサインイン';

  @override
  String get connectToAddItems => '接続してカートに商品を追加';

  @override
  String get setPreferredStore => 'お気に入りの店を設定';

  @override
  String get searchByZipCode => '郵便番号で検索';

  @override
  String get disconnect => '切断';

  @override
  String get apiKeySaved => 'APIキーを保存しました';

  @override
  String get findYourKrogerStore => 'Krogerの店舗を探す';

  @override
  String get enterZipCode => '郵便番号を入力';

  @override
  String storeSet(String name) {
    return '店舗を設定しました：$name';
  }

  @override
  String get menuImportSubtitle => 'Instagram、TikTok、ウェブサイト...';

  @override
  String get menuSyncToMobile => 'モバイルに同期';

  @override
  String get menuSyncToDesktop => 'パソコンに同期';

  @override
  String get menuTransferToPhone => 'スマートフォンにデータ転送';

  @override
  String get menuTransferToDevice => '別のデバイスにデータ転送';

  @override
  String get menuProfile => 'プロフィール';

  @override
  String get menuProfileSubtitle => '統計と進捗を表示';

  @override
  String get menuAchievementsSubtitle => '報酬をアンロック';

  @override
  String get menuCosmetics => 'コスメティクス';

  @override
  String get menuCosmeticsSubtitle => '外観をカスタマイズ';

  @override
  String get menuLeaderboardsSubtitle => '他のユーザーと競争';

  @override
  String get menuBossBattles => 'ボス戦';

  @override
  String get menuBossBattlesSubtitle => '壮大な料理チャレンジ';

  @override
  String get menuImportRecipes => 'レシピをインポート';

  @override
  String get menuHelpSupport => 'ヘルプ・サポート';

  @override
  String menuAppVersion(String version) {
    return 'Recipe Spellbook v$version';
  }

  @override
  String get menuShareApp => 'Recipe Spellbookをシェア';

  @override
  String get menuShareSubtitle => '友だちや家族を一緒に料理に招待しましょう！';

  @override
  String get menuShareMessage => 'Recipe Spellbookをぜひチェックしてみてください。最高のレシピアプリです！ https://recipespellbook.app/get';

  @override
  String get signIn => 'サインイン';

  @override
  String get helpFromWebsite => 'ウェブサイトから';

  @override
  String get helpFromWebsiteDesc => '任意のレシピ本で＋をタップして、レシピURLを貼り付けてください。';

  @override
  String get helpFromSocial => 'InstagramまたはTikTokから';

  @override
  String get helpFromSocialDesc => 'レシピ投稿のリンクをコピーして、＋をタップして貼り付けてください。';

  @override
  String get helpFromPhoto => '写真から';

  @override
  String get helpFromPhotoDesc => '本のレシピを写真に撮ってください。＋をタップして画像を選択。';

  @override
  String get helpFromPdf => 'PDFから';

  @override
  String get helpFromPdfDesc => '＋をタップしてファイルを選択してPDFをインポート。';

  @override
  String get helpFromText => 'テキストから';

  @override
  String get helpFromTextDesc => 'レシピのテキストをコピーして、＋をタップして貼り付け。';

  @override
  String get helpFromPaprika => 'Paprikaから';

  @override
  String get helpFromPaprikaDesc => 'Paprikaでエクスポートに移動してHTML形式を選択。';

  @override
  String get helpFromOtherApps => '他のアプリから';

  @override
  String get helpFromOtherAppsDesc => 'ほとんどのレシピアプリはHTMLまたはテキストでエクスポートできます。';

  @override
  String get helpCloudSync => 'クラウド同期';

  @override
  String get accountTitle => 'アカウント';

  @override
  String get accountCloudSync => 'クラウド同期';

  @override
  String get accountSyncNow => '今すぐ同期';

  @override
  String get accountIntegrations => '連携';

  @override
  String get accountDangerZone => '危険ゾーン';

  @override
  String get purchasesRestored => '購入を正常に復元しました！';

  @override
  String get noPurchasesFound => '以前の購入が見つかりません。';

  @override
  String get restoreFailed => '復元に失敗しました。もう一度お試しください。';

  @override
  String get restorePurchasesLong => '購入を復元';

  @override
  String get cancelled => 'キャンセル済み';

  @override
  String get accessUntil => 'アクセス期限';

  @override
  String get renews => '更新日';

  @override
  String get plan => 'プラン';

  @override
  String get upgradeDescription => 'クラウド同期、スマートインポートなどをアンロック。';

  @override
  String get syncDescription => 'デバイス間でレシピを同期します。';

  @override
  String get sync => '同期';

  @override
  String get signInToSync => '同期するにはサインイン';

  @override
  String get signInSyncDesc => 'レシピをバックアップし、複数のデバイスで同期し、プレミアム機能をアンロック。';

  @override
  String get continueWithGoogle => 'Googleで続ける';

  @override
  String get continueWithApple => 'Appleで続ける';

  @override
  String get signOut => 'サインアウト';

  @override
  String get signOutQuestion => 'サインアウトしますか？';

  @override
  String get signOutDesc => 'レシピはこのデバイスに残ります。';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountQuestion => 'アカウントを削除しますか？';

  @override
  String get deleteAccountDesc => 'アカウントとすべての同期データが完全に削除されます。\n\nローカルに保存されたレシピは削除されません。';

  @override
  String get deletePermanently => '完全に削除';

  @override
  String get deleteAccountFailed => 'アカウントの削除に失敗しました。';

  @override
  String get signInToApp => 'Recipe Spellbookにサインイン';

  @override
  String get signInSyncLong => 'レシピを同期し、クラウドバックアップをアンロックし、Pro機能にアクセス。';

  @override
  String get recipesStayOnDevice => 'レシピはアカウントなしでもこのデバイスに残ります。';

  @override
  String get upgradeToPro => 'Proにアップグレード';

  @override
  String get affluentLabsPro => 'Affluent Labs Pro';

  @override
  String cancelledAccessUntil(String date) {
    return 'キャンセル済み：$dateまでアクセス可';
  }

  @override
  String get lifetimeNeverExpires => 'ライフタイム：期限なし';

  @override
  String renewsDate(String date) {
    return '$dateに更新';
  }

  @override
  String get manageSubscription => 'サブスクリプションを管理';

  @override
  String get tierPremium => 'プレミアム';

  @override
  String get tierStandard => 'スタンダード';

  @override
  String get tierBasic => 'ベーシック';

  @override
  String get tierFree => '無料';

  @override
  String tierPlan(String tier) {
    return '$tierプラン';
  }

  @override
  String get upgradeArrow => 'アップグレード →';

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncing => '同期中...';

  @override
  String lastSynced(String time) {
    return '最終同期 $time';
  }

  @override
  String get notYetSynced => 'まだ同期していません';

  @override
  String get cloudSyncSection => 'クラウド同期';

  @override
  String get noRecipesPlannedThisWeek => '今週計画されたレシピがありません';

  @override
  String get todayBadge => '今日';

  @override
  String get noCourseAssigned => 'コースなし';

  @override
  String get uncategorized => 'カテゴリなし';

  @override
  String get allRecipesHaveCourse => 'すべてのレシピにコースが設定されています！';

  @override
  String get allRecipesCategorized => 'すべてのレシピがカテゴリ分けされています！';

  @override
  String get greatJobOrganizing => 'よく整理されています！';

  @override
  String countOfTotal(int count, int total) {
    return '$total件中$count件';
  }

  @override
  String get tapToAssignCourse => 'タップしてコースを割り当て';

  @override
  String get tapToAssignCategory => 'タップしてカテゴリを割り当て';

  @override
  String deleteCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0を削除しますか？';
  }

  @override
  String countRecipesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0をゴミ箱に移動しました';
  }

  @override
  String get setCourse => 'コースを設定';

  @override
  String get setCategory => 'カテゴリを設定';

  @override
  String courseSetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0にコースを設定しました';
  }

  @override
  String categorySetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0にカテゴリを設定しました';
  }

  @override
  String countRecipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0をお気に入りに追加しました';
  }

  @override
  String get bulkCourse => 'コース';

  @override
  String get bulkCategory => 'カテゴリ';

  @override
  String get bulkFavorite => 'お気に入り';

  @override
  String get aiImportTitle => 'AIでインポート';

  @override
  String get aiCopyPrompt => 'プロンプトをコピー';

  @override
  String get aiCopyPromptSubtitle => 'これをChatGPT、Claude、Geminiなど任意のAIにレシピと一緒に貼り付けてください。';

  @override
  String get aiCopied => 'コピーしました！';

  @override
  String get aiCopyToClipboard => 'プロンプトをコピー';

  @override
  String get aiPreviewPrompt => 'プロンプトをプレビュー';

  @override
  String get aiPasteOutput => 'AI出力を貼り付け';

  @override
  String get aiPasteSubtitle => 'AIのJSONを貼り付けるか.jsonファイルをインポートしてください。';

  @override
  String get aiPasteFirst => '最初にJSONを貼り付けるか読み込んでください。';

  @override
  String aiFailedReadFile(String error) {
    return 'ファイルの読み込みに失敗しました：$error';
  }

  @override
  String get aiUntitledRecipe => '無題のレシピ';

  @override
  String get aiImporting => 'インポート中...';

  @override
  String get aiImportToCookbook => 'レシピ本にインポート';

  @override
  String get aiImportSuccess => 'レシピのインポートに成功しました！';

  @override
  String aiImportedInto(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを$cookbookにインポートしました。',
      one: 'レシピを$cookbookにインポートしました。',
    );
    return '$_temp0';
  }

  @override
  String get aiNoCookbook => 'インポート先のレシピ本がありません。先にレシピ本を追加してください。';

  @override
  String get aiPreviewImport => 'プレビューしてインポート';

  @override
  String get aiPromptCopied => 'プロンプトをコピーしました！レシピと一緒に任意のAIに貼り付けてください。';

  @override
  String get aiLoadJsonFile => '.jsonファイルを読み込む';

  @override
  String get aiPaste => '貼り付け';

  @override
  String get aiTipsTitle => 'ヒント';

  @override
  String get aiTip1 => 'ChatGPT、Claude、Gemini、Copilotなど任意のAIで動作';

  @override
  String get aiTip2 => 'レシピの写真を撮ってプロンプトと一緒に貼り付けることもできます';

  @override
  String get aiTip3 => 'AIは手書き、印刷、またはウェブのレシピを変換します';

  @override
  String get aiTip4 => 'JSONにエラーがある場合は、AIに修正を依頼してください';

  @override
  String aiServingsLabel(int count) {
    return '$count人分';
  }

  @override
  String aiPrepLabel(String minutes) {
    return '$minutes分準備';
  }

  @override
  String aiCookLabel(String minutes) {
    return '$minutes分調理';
  }

  @override
  String aiIngredientsCount(int count) {
    return '材料（$count種）';
  }

  @override
  String aiStepsCount(int count) {
    return '手順（$countステップ）';
  }

  @override
  String get restoreAllWarnings => 'すべての警告を復元';

  @override
  String get warningsRestoredForRecipe => 'このレシピの警告を復元しました';

  @override
  String get restoreAllWarningsQuestion => 'すべての警告を復元しますか？';

  @override
  String get restoreAll => 'すべて復元';

  @override
  String get allWarningsRestored => 'すべての警告を復元しました';

  @override
  String dismissedWarnings(int count) {
    return '$count件非表示';
  }

  @override
  String get restoringPurchases => '購入を復元中...';

  @override
  String get restorePurchases => '復元';

  @override
  String get compareAllPlans => 'すべてのプランを比較';

  @override
  String get oneTimeTab => '一回払い';

  @override
  String get payOnceKeepForever => '一度払えばずっと使える';

  @override
  String get cloudSyncFreeTrial => '1週間無料でお試し';

  @override
  String get cloudSyncFeature => 'Cloud Sync';

  @override
  String get cloudSyncFamilyFeature => 'Cloud Sync+';

  @override
  String get unableToLoadProducts => '製品を読み込めません。';

  @override
  String get noOfferingsAvailable => '利用可能なオファーがありません。';

  @override
  String purchaseFailed(String error) {
    return '購入に失敗しました：$error';
  }

  @override
  String get hintProductExample => '例：有機トマトソース';

  @override
  String get previewPhoto => '写真をプレビュー';

  @override
  String get retake => '撮り直す';

  @override
  String get usePhoto => 'この写真を使用';

  @override
  String get takePhoto => '写真を撮る';

  @override
  String get chooseFromGallery => 'ギャラリーから選択';

  @override
  String get removeImage => '画像を削除';

  @override
  String get tipsPlaceholder => 'ヒント、バリエーション、保存方法...';

  @override
  String get totalCalories => '合計カロリー';

  @override
  String get caloriesPerServing => 'カロリー/人分';

  @override
  String get totalNutrition => '合計';

  @override
  String get linkRecipe => 'レシピをリンク';

  @override
  String get addIngredient => '材料を追加';

  @override
  String get searchRecipesToLink => 'リンクするレシピを検索...';

  @override
  String linkToIngredient(String name) {
    return '「$name」にリンク';
  }

  @override
  String errorSavingRecipe(String error) {
    return '保存エラー：$error';
  }

  @override
  String deleteSelectedCount(int count) {
    return '$count件削除';
  }

  @override
  String get takeAPhoto => '写真を撮る';

  @override
  String get defaultLabel => 'デフォルト';

  @override
  String get scaleRecipe => 'レシピをスケール';

  @override
  String get scaleHint => '例：2.5';

  @override
  String get badgePinned => '固定';

  @override
  String get badgeRecentlyViewed => '最近見た';

  @override
  String get displayOptions => '表示オプション';

  @override
  String get showMealPlan => '食事プランを表示';

  @override
  String get showMealPlanSubtitle => '今日の計画されたレシピを表示';

  @override
  String get showPinnedRecipes => '固定レシピを表示';

  @override
  String get showPinnedSubtitle => '固定レシピを表示';

  @override
  String get showRecentHistory => '最近の履歴を表示';

  @override
  String get showRecentSubtitle => '最近見たレシピを表示';

  @override
  String versionLabel(String version) {
    return 'バージョン $version';
  }

  @override
  String get measurementsUS => 'カップ、スプーン、オンス、°F';

  @override
  String get measurementsMetric => 'ミリリットル、グラム、°C';

  @override
  String defaultRecipesImported(int count) {
    return '$count件のデフォルトレシピをインポートしました！';
  }

  @override
  String get shoppingListGeneratorTitle => '買い物リストジェネレーター';

  @override
  String get exitShoppingListGeneratorQuestion => 'ジェネレーターを終了しますか？';

  @override
  String reviewAndAddItems(int count) {
    return '確認して追加（$count個）';
  }

  @override
  String addedTotalItemsToList(int count) {
    return 'リストに$count個追加しました';
  }

  @override
  String scaleMultiplier(String scale) {
    return '$scale倍';
  }

  @override
  String get printIngredients => '材料';

  @override
  String get printInstructions => '手順';

  @override
  String get printNotes => 'メモ';

  @override
  String printPrep(int minutes) {
    return '準備：$minutes分';
  }

  @override
  String printCook(int minutes) {
    return '調理：$minutes分';
  }

  @override
  String get printFooter => 'Recipe Spellbookより印刷';

  @override
  String printPage(int current, int total) {
    return '$current/$totalページ';
  }

  @override
  String get menuNavigation => 'ナビゲーション';

  @override
  String get menuImport => 'インポート';

  @override
  String get menuKitchenBuddyMode => 'キッチンバディ';

  @override
  String get menuSocial => 'ソーシャル';

  @override
  String get menuApp => 'アプリ';

  @override
  String get historyCount => '履歴件数';

  @override
  String get historyCountSubtitle => '表示する最近のレシピの最大数';

  @override
  String get restoreAllWarningsDesc => 'これによりすべてのレシピのアレルギー警告が再有効化されます。';

  @override
  String get signInToContinue => '続けるにはサインイン';

  @override
  String get signInForPurchaseDesc => '購入前にアカウントが必要です。';

  @override
  String get menuAchievements => '実績';

  @override
  String get menuLeaderboards => 'ランキング';

  @override
  String get requiresPremium => 'プレミアムが必要です';

  @override
  String deleteCount(int count) {
    return '$count件削除';
  }

  @override
  String get tapToSelectPhoto => 'タップしてギャラリーまたはカメラから選択';

  @override
  String get rating => '評価';

  @override
  String get usUnits => 'カップ、大さじ、オンス、°F';

  @override
  String get metricUnits => 'ミリリットル、グラム、°C';

  @override
  String selectedCount(int count) {
    return '$count件選択中';
  }

  @override
  String deleteRecipesConfirm(int count) {
    return '$count件のレシピを削除しますか？';
  }

  @override
  String courseSetForRecipes(int count) {
    return '$count件のレシピにコースを設定しました';
  }

  @override
  String get recipeImportedSuccess => 'レシピのインポートに成功しました！';

  @override
  String get promptCopied => 'プロンプトをコピーしました！レシピと一緒に任意のAIに貼り付けてください。';

  @override
  String get importFromAI => 'AIでインポート';

  @override
  String get paste => '貼り付け';

  @override
  String get previewAndImport => 'プレビューしてインポート';

  @override
  String get signInDescription => 'レシピを保存し、複数のデバイスで同期。';

  @override
  String get signOutConfirmTitle => 'サインアウトしますか？';

  @override
  String get signOutConfirmMessage => 'レシピはこのデバイスに残ります。';

  @override
  String get deleteAccountConfirmTitle => 'アカウントを削除しますか？';

  @override
  String get deleteAccountConfirmMessage => 'アカウントが完全に削除されます。\n\nローカルレシピは削除されません。';

  @override
  String planLabel(String label) {
    return '$labelプラン';
  }

  @override
  String permanentlyDeleteWarning(String scope) {
    return '$scopeが完全に削除されます。この操作は取り消せません。';
  }

  @override
  String recipesMovedToTrash(int count) {
    return '$count件のレシピをゴミ箱に移動しました';
  }

  @override
  String recipesFavorited(int count) {
    return '$count件のレシピをお気に入りに追加しました';
  }

  @override
  String get upgradeRecipeSpellbook => 'Recipe Spellbookをアップグレード';

  @override
  String get choosePlanSubtitle => 'あなたのキッチンに合ったプランを選んでください';

  @override
  String get bestValue => 'ベストバリュー';

  @override
  String get save16Badge => '16%節約';

  @override
  String get monthly => '月払い';

  @override
  String get signInRequiredBeforePurchase => '購入前にサインインが必要です';

  @override
  String get terms => '利用規約';

  @override
  String get privacy => 'プライバシー';

  @override
  String get comparePlans => 'プランを比較';

  @override
  String get featureCloudSyncPersonal => 'クラウド同期（個人）';

  @override
  String get featurePhotosOnSteps => 'ステップに写真';

  @override
  String get featureCloudStorageLimited => 'クラウドストレージ：制限あり';

  @override
  String get featureFamilySharing5 => 'ファミリー共有（30名）';

  @override
  String get featureCloudStorage => 'クラウドストレージ';

  @override
  String get featureSharedLists => '共有買い物リスト';

  @override
  String get featureSharedCookbooks => '共有レシピ本';

  @override
  String get featureSharedMealPlan => '共有食事プラン';

  @override
  String get featureAutoBackups => '自動バックアップ';

  @override
  String get featureFamilySharing10 => 'ファミリー共有（10名）';

  @override
  String get featurePrioritySync => '優先同期';

  @override
  String get featureFutureAdvanced => '将来の高度な機能を含む';

  @override
  String get tierCloudSync => 'Cloud\nSync';

  @override
  String get tierCloudSyncPlus => 'Cloud\nSync+';

  @override
  String get comparePrice => '価格';

  @override
  String get compareDeviceTransfer => 'デバイス転送';

  @override
  String get qrCode => 'QRコード';

  @override
  String get cloud => 'クラウド';

  @override
  String get comparePhotoStorage => '写真ストレージ';

  @override
  String get compareStepPhotos => 'ステップ写真';

  @override
  String get compareFamilySharing => 'ファミリー共有';

  @override
  String get compareSharedLists => '共有リスト';

  @override
  String get compareSharedCookbooks => '共有レシピ本';

  @override
  String get compareSharedMealPlan => '共有食事プラン';

  @override
  String get compareBackups => 'バックアップ';

  @override
  String get compareCloudStorage => 'クラウドストレージ';

  @override
  String get compareCloudStorageBasic => 'ベーシック';

  @override
  String get compareCloudStorageStandard => 'スタンダード';

  @override
  String get compareCloudStorageExtended => '拡張';

  @override
  String get printOf => '/';

  @override
  String get printRecipe => '印刷';

  @override
  String get stackedLayout => 'スタックレイアウト';

  @override
  String get tabbedLayout => 'タブレイアウト';

  @override
  String get printLabelIngredients => '材料';

  @override
  String get printLabelInstructions => '手順';

  @override
  String get printLabelNotes => 'メモ';

  @override
  String get printLabelPrep => '準備';

  @override
  String get printLabelCook => '調理';

  @override
  String get printLabelFooter => 'Recipe Spellbookより印刷';

  @override
  String get printLabelPage => 'ページ';

  @override
  String get printLabelOf => '/';

  @override
  String get smallerText => '文字を小さく';

  @override
  String get largerText => '文字を大きく';

  @override
  String get textSize => '文字サイズ';

  @override
  String get ingredientPreview => '材料プレビュー';

  @override
  String get resetToDefault => 'デフォルトに戻す';

  @override
  String get learnMore => '詳細を見る';

  @override
  String get retry => '再試行';

  @override
  String get upgrade => 'アップグレード';

  @override
  String get cookingMode => '調理モード';

  @override
  String get mealTypeDessert => 'デザート';

  @override
  String get noContentToSave => '保存するコンテンツがありません';

  @override
  String get recipeSaved => 'レシピを保存しました！';

  @override
  String get qrScanningMobileOnly => 'QRスキャンはモバイルのみ利用可能です。';

  @override
  String get communityComingSoon => 'コミュニティ機能は近日公開！';

  @override
  String somethingWentWrong(String error) {
    return 'エラーが発生しました：$error';
  }

  @override
  String starterRecipesAdded(int count) {
    return '$count件のスターターレシピを追加しました！🎉';
  }

  @override
  String get enterAtLeastOneNutrient => 'カロリーまたは少なくとも1つのマクロ栄養素を入力してください';

  @override
  String addedToMealPlan(String mealType, String date) {
    return '$dateの$mealTypeに追加しました';
  }

  @override
  String get noItemsFoundInText => 'テキストに商品が見つかりません';

  @override
  String get noTextFoundInImage => '画像にテキストが見つかりません';

  @override
  String get addDayToShoppingList => '今日をリストに追加';

  @override
  String get sendDayToShoppingList => '今日をリストに送る';

  @override
  String get sectionSchedule => 'スケジュール';

  @override
  String get sectionMeal => '食事';

  @override
  String get changeTime => '時間を変更';

  @override
  String get replaceMeal => '食事を差し替え';

  @override
  String get cardColor => 'カードの色';

  @override
  String get mealColorAuto => '自動';

  @override
  String get removeMeal => '食事を削除';

  @override
  String removeMealConfirm(String recipeName) {
    return 'この日から$recipeNameを削除しますか？';
  }

  @override
  String get actionRemove => '削除';

  @override
  String get plannerMealRemoved => '食事を削除しました';

  @override
  String plannerMealsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の食事を削除しました',
    );
    return '$_temp0';
  }

  @override
  String plannerMealsMoved(String date) {
    return '$dateに移動しました';
  }

  @override
  String get plannerChangeMealType => '食事の種類を変更';

  @override
  String get plannerMoveToDate => '別の日に移動';

  @override
  String get weekStartsOn => '週の始まり';

  @override
  String get monday => '月曜日';

  @override
  String get saturday => '土曜日';

  @override
  String get sunday => '日曜日';

  @override
  String get ingredientHeader => '見出し';

  @override
  String get ingredientHeaderHint => '例：ソース用';

  @override
  String get settingsWeekStartDay => '週の始まり';

  @override
  String get settingsSurpriseMe => '「おまかせ」カードを表示';

  @override
  String get settingsSurpriseMeSubtitle => 'ホーム画面にレシピ提案カードを表示';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotifCooking => '料理リマインダー';

  @override
  String get settingsNotifCookingSubtitle => '食事計画のアラートと料理リマインダー';

  @override
  String get settingsNotifCommunity => 'コミュニティ更新';

  @override
  String get settingsNotifCommunitySubtitle => 'あなたのレシピへのダウンロード、評価、コメント';

  @override
  String get settingsNotifAchievements => '実績';

  @override
  String get settingsNotifAchievementsSubtitle => '実績解除とマイルストーンアラート';

  @override
  String get settingsNotifBuddy => 'バディのリマインダー';

  @override
  String get settingsNotifBuddySubtitle => 'キッチンバディの連続ログインとコインボーナス';

  @override
  String get settingsNotifManagePreferences => '通知設定を管理';

  @override
  String get settingsNotifNewDownloads => '新しいダウンロード';

  @override
  String get settingsNotifNewDownloadsSubtitle => '公開したレシピを誰かがダウンロードした時';

  @override
  String get settingsNotifRatingUpdates => '評価の更新';

  @override
  String get settingsNotifRatingUpdatesSubtitle => '公開したレシピに新しい評価がついた時';

  @override
  String get settingsNotifComments => 'コメント';

  @override
  String get settingsNotifCommentsSubtitle => 'レシピに誰かがコメントした時';

  @override
  String get settingsNotifSyncNote => '通知設定はアカウントと同期されます。';

  @override
  String get tuesday => '火曜日';

  @override
  String get wednesday => '水曜日';

  @override
  String get thursday => '木曜日';

  @override
  String get friday => '金曜日';

  @override
  String shoppingAddedToList(int count, String listName) {
    return '「$listName」に$count個追加しました';
  }

  @override
  String shoppingAddedAndCombined(int added, int combined, String listName) {
    return '「$listName」に$added個追加、$combined個結合しました';
  }

  @override
  String shoppingItemsUpdated(int count, String listName) {
    return '「$listName」の$count個を更新しました';
  }

  @override
  String shoppingAddError(String message) {
    return 'エラー：$message';
  }

  @override
  String get editCookbook => 'レシピ本を編集';

  @override
  String get newCookbook => '新しいレシピ本';

  @override
  String get tapToAddCoverImage => 'タップしてカバー画像を追加';

  @override
  String get cookbookDescriptionLabel => '説明';

  @override
  String get cookbookDescriptionHint => 'レシピのコレクション...';

  @override
  String get cookbookNameRequired => '名前を入力してください';

  @override
  String get addCover => 'カバーを追加';

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return '$_temp0';
  }

  @override
  String cookbookDeleteWithRecipes(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピ',
    );
    return 'このレシピ本には$_temp0があります。ゴミ箱に移動されます。\n\n「$name」を削除してもよろしいですか？';
  }

  @override
  String cookbookDeleteConfirmNamed(String name) {
    return '「$name」を削除してもよろしいですか？';
  }

  @override
  String get cookbookLeave => 'レシピ本から退出';

  @override
  String cookbookLeaveConfirm(String name) {
    return '「$name」から退出しますか？このデバイスから消えますが、レシピはすべて所有者の元に残ります。戻るには新しい招待をもらってください。';
  }

  @override
  String get cookbookLeaveFailed => 'レシピ本から退出できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get shareCookbook => 'レシピ本を共有';

  @override
  String get cookbookEmpty => 'このレシピ本には共有するレシピがありません';

  @override
  String get recipes => 'レシピ';

  @override
  String get sendSuggestion => '提案を送る';

  @override
  String get sendSuggestionSubtitle => 'Recipe Spellbookの改善にご協力ください';

  @override
  String get reportBug => 'バグを報告';

  @override
  String get reportBugSubtitle => 'うまく動作しないことがありますか？';

  @override
  String get joinDiscord => 'Discordに参加';

  @override
  String get joinDiscordSubtitle => 'サポートを受けてレシピを共有';

  @override
  String get mealTypeAppetizer => '前菜';

  @override
  String get allergenContains => '含有';

  @override
  String get settingsIngredientLayout => '材料レイアウト';

  @override
  String get ingredientLayoutInline => 'インライン：小さじ1バター';

  @override
  String get ingredientLayoutColumnar => 'カラム：量を揃える';

  @override
  String get settingsIngredientLayoutDescription => '材料の量と名前の表示方法を選択。';

  @override
  String get ingredientLayoutInlineDescription => '量、単位、名前を自然な流れで';

  @override
  String get ingredientLayoutColumnarDescription => '量を固定カラムに揃える';

  @override
  String get ingredientLayoutInfoText => 'この設定はレシピビュー、リスト生成、印刷レシピに適用されます。';

  @override
  String get searchCookbooks => 'レシピ本を検索...';

  @override
  String get aboutWebsite => 'ウェブサイト';

  @override
  String get aboutPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get aboutPrivacyPolicySub => 'データの取り扱い方';

  @override
  String get aboutTermsOfService => '利用規約';

  @override
  String get aboutTermsOfServiceSub => '利用条件';

  @override
  String get aboutCommunity => 'コミュニティ';

  @override
  String get aboutCommunitySub => 'Discordサーバーに参加';

  @override
  String get aboutReportBug => 'バグを報告';

  @override
  String get aboutReportBugSub => 'アプリの改善にご協力ください';

  @override
  String get aboutRateApp => 'アプリを評価';

  @override
  String get aboutRateAppSub => 'ストアにレビューを残す';

  @override
  String get aboutLicenses => 'オープンソースライセンス';

  @override
  String get aboutLicensesSub => '使用しているサードパーティソフトウェア';

  @override
  String get sortOrder => '並び順';

  @override
  String get ingredientAddHeader => '見出しを追加';

  @override
  String get saveAsRecipe => 'レシピとして保存';

  @override
  String get exportFullBackup => '完全バックアップ';

  @override
  String get exportCookbooksRecipes => 'レシピ本とレシピ';

  @override
  String get exportShoppingLists => '買い物リスト';

  @override
  String get exportMealPlans => '食事プラン';

  @override
  String get exportTags => 'タグ';

  @override
  String get exportCategories => 'カスタムカテゴリ';

  @override
  String get exportCourses => 'カスタムコース';

  @override
  String get createRecipeManually => 'またはレシピを手動で作成';

  @override
  String get transferYourRecipes => 'レシピを転送';

  @override
  String get transferUpgradeBanner => '自動同期をご希望ですか？プレミアムにアップグレードしてすべてのデバイスでクラウド同期。';

  @override
  String get transferCodeLength => 'コードは6文字でなければなりません';

  @override
  String get transferItemRecipes => 'すべてのレシピ';

  @override
  String get transferItemCookbooks => 'レシピ本とカテゴリ';

  @override
  String get transferItemMealPlans => '食事プラン';

  @override
  String get transferItemShoppingLists => '買い物リスト';

  @override
  String get transferItemSettings => 'アプリ設定';

  @override
  String get transferItemAccount => 'アカウントサインイン（送信者がログインしている場合）';

  @override
  String get codeCopied => 'コードをコピーしました！';

  @override
  String get transferTitle => 'データ転送';

  @override
  String get transferReceiveSubtitle => '送信デバイスのコードを入力するかQRをスキャン';

  @override
  String get transferPreparing => 'データを準備中...';

  @override
  String get transferFailed => '転送に失敗しました';

  @override
  String get transferScanDesc => '他のデバイスでこのQRをスキャンするか、下のコードを入力してください。';

  @override
  String get transferReady => '転送の準備ができました';

  @override
  String get transferCodeExpires => 'このコードは15分間有効です';

  @override
  String transferCodeExpiresAt(String time) {
    return 'このコードの有効期限は$timeです';
  }

  @override
  String transferPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の写真は転送に収まらなかったため、このデバイスに残ります。',
    );
    return '$_temp0すべての写真ごと移すには、このコードは使わないでください。代わりに、このデバイスの設定で「データをエクスポート」を、もう一方のデバイスで「データをインポート」を使ってください。';
  }

  @override
  String get transferPhotosLeftOutTitle => '一部の写真は転送できません';

  @override
  String transferPhotosLeftOutAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の写真は転送に収まらないため、このデバイスに残ります。',
    );
    return '$_temp0バックアップファイルならすべての写真を移せます。キャンセルしてから、このデバイスの設定で「データをエクスポート」を、もう一方のデバイスで「データをインポート」を使ってください。どちらか一方の方法だけを使ってください。転送の後にバックアップをインポートすると、すべてのレシピが二重に追加されます。';
  }

  @override
  String get transferSendWithoutPhotos => '写真なしで送信';

  @override
  String get transferSignInToSend => 'レシピを別のデバイスに送るにはサインインしてください。受け取る側のデバイスにアカウントは必要ありません。';

  @override
  String get transferComplete => '転送完了！';

  @override
  String transferAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピはすでにこのデバイスにあったため、そのままにしました。',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountSynced => '送信者からアカウントにサインインしました';

  @override
  String get transferScanQr => 'QRコードをスキャン';

  @override
  String get transferScanQrDesc => '他のデバイスのQRにカメラを向けてください';

  @override
  String get transferEnterCode => '転送コードを入力';

  @override
  String get transferWhatMoves => '転送される内容：';

  @override
  String get transferMergeNote => 'このデバイスの既存データは統合されます。重複はスキップされます。';

  @override
  String get transferErrorTooLarge => 'ライブラリが大きすぎるため、1回の転送では送れません。設定の「データをエクスポート」でバックアップファイルを作成し、もう一方のデバイスで「データをインポート」を使ってください。';

  @override
  String get transferErrorOffline => 'サーバーに接続できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get transferErrorServer => 'サーバーが転送を完了できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get transferErrorCodeNotFound => '転送コードが見つかりません。コードを確認して、もう一度お試しください。';

  @override
  String get transferErrorCodeExpired => 'この転送コードは有効期限が切れています。送信側のデバイスで新しいコードを作成してください。';

  @override
  String get transferErrorCodeUsed => 'この転送コードはすでに使用されています。転送が完了しなかった場合は、送信側のデバイスで新しいコードを作成してください。同じデータが二重にインポートされることはありません。';

  @override
  String get transferErrorSyncRunning => '同期中です。しばらくしてからもう一度お試しください。';

  @override
  String get transferErrorUnreadable => 'この転送データを読み取れませんでした。送信側のデバイスで新しいコードを作成してください。';

  @override
  String get transferErrorNotSaved => '転送データは届きましたが、保存できませんでした。このデバイスのデータは何も変更されていません。同じコードでもう一度お試しください。';

  @override
  String get transferPointCamera => '送信デバイスのQRコードにカメラを向けてください';

  @override
  String get labelPrepMin => '準備（分）';

  @override
  String get labelCookMin => '調理（分）';

  @override
  String get labelTotalCal => '合計カロリー';

  @override
  String get labelCalPerServing => 'カロリー/1人分';

  @override
  String get tooltipViewSize => '表示サイズ';

  @override
  String get pantryClearTitle => 'パントリーをクリアしますか？';

  @override
  String get pantryAddHint => 'パントリーに商品を追加...';

  @override
  String get pantryAddStaples => 'すべての定番を追加';

  @override
  String get pantrySearchHint => 'パントリーを検索...';

  @override
  String get settingsRecipesShopping => 'レシピと買い物';

  @override
  String get settingsAdvanced => '詳細設定';

  @override
  String get settingsAdvancedSubtitle => 'タグ、コース、カテゴリなど';

  @override
  String get settingsRestoreDefaults => 'スターターレシピを復元';

  @override
  String get settingsRestoreDefaultsSubtitle => '10件のスターターレシピを再追加';

  @override
  String get settingsRestoreDefaultsConfirm => '10件のスターターレシピをレシピ本に追加しますか？既存のレシピには影響しません。';

  @override
  String get settingsDeleteData => 'データを削除';

  @override
  String get settingsDeleteDataSubtitle => 'アプリまたはクラウドデータを消去';

  @override
  String get settingsUpgradeSubtitle => 'クラウド同期、写真など';

  @override
  String get settingsTextSizeSubtitle => 'アプリ全体のテキストサイズを調整';

  @override
  String get settingsGoogleOrApple => 'GoogleまたはApple';

  @override
  String get alwaysVisible => '常に表示';

  @override
  String get chartNumbers => '数字';

  @override
  String get chartDonut => 'ドーナツ';

  @override
  String get chartBars => '棒グラフ';

  @override
  String get unitKcal => 'kcal';

  @override
  String get nutritionCustomScale => 'カスタムスケール';

  @override
  String get nutritionScaleLabel => '倍率';

  @override
  String get nutritionScaleHint => '例：0.5、1.5、3.0';

  @override
  String get nutritionSet => '設定';

  @override
  String get nutritionApplyRecalculate => '適用して再計算';

  @override
  String get calAbbrev => 'kcal';

  @override
  String get nutritionServingSizeHint => '例：1カップ、100g';

  @override
  String get shoppingExportList => 'リストをエクスポート';

  @override
  String get shoppingExportListSubtitle => 'テキストファイルとして共有またはバックアップ';

  @override
  String get shoppingImportList => 'リストをインポート';

  @override
  String get shoppingImportListSubtitle => 'ファイル、写真、またはテキストから商品を追加';

  @override
  String get shoppingScanBarcodeSubtitle => '商品を検索して追加';

  @override
  String get exportBackupFile => 'バックアップファイル';

  @override
  String get exportBackupFileSubtitle => '別のデバイスやアプリへの転送用';

  @override
  String get exportFormattedList => 'フォーマット付きリスト';

  @override
  String get exportFormattedListSubtitle => 'チェックボックス付き、メモアプリに最適';

  @override
  String get exportPlainText => 'プレーンテキスト';

  @override
  String get exportPlainTextSubtitle => 'シンプルなリスト、どこにでも貼り付け可';

  @override
  String get importFromBackupFile => 'バックアップファイルから';

  @override
  String get importFromBackupSubtitle => 'Recipe Spellbookのバックアップをインポート';

  @override
  String get importFromTextShoppingSubtitle => '商品リストを貼り付けまたは入力';

  @override
  String get importFromPhotoOcrSubtitle => '手書きまたは印刷されたリストをOCRスキャン';

  @override
  String get importFromPhotoGallerySubtitle => '写真を撮るかギャラリーから選択';

  @override
  String get shoppingSendToStore => 'ストアに送る';

  @override
  String get shoppingSendToCart => 'カートに送る';

  @override
  String get shoppingCopyToClipboard => 'リストをクリップボードにコピー';

  @override
  String get shoppingGoToCart => 'カートに移動';

  @override
  String get shoppingAddItems => '商品を追加';

  @override
  String get shoppingAddItemHintLong => '例：小麦粉2カップ、鶏胸肉...';

  @override
  String get importReviewItems => '商品を確認';

  @override
  String get importNoItemsDetected => '商品が検出されませんでした';

  @override
  String get mealPlanDate => '日付';

  @override
  String get mealPlanThisWeekend => '今週末';

  @override
  String get menuKitchenBuddy => 'キッチンバディ';

  @override
  String get menuTools => 'ツール';

  @override
  String get menuSupport => 'サポート';

  @override
  String get menuHowCanWeHelp => 'お手伝いしましょうか？';

  @override
  String get menuGetInTouch => 'お問い合わせやガイドの閲覧。';

  @override
  String get menuVisitWebsite => 'ウェブサイトを見る';

  @override
  String get feedbackTitleLabel => 'タイトル';

  @override
  String get feedbackDetailsLabel => '詳細';

  @override
  String get feedbackDescriptionLabel => '説明';

  @override
  String get menuSigningIn => 'サインイン中…';

  @override
  String get menuSignInSync => 'サインインして同期・バックアップ';

  @override
  String get tagsSave => 'タグを保存';

  @override
  String get recipeFieldCategories => 'カテゴリ';

  @override
  String get selectCategories => 'カテゴリを選択';

  @override
  String get searchOrCreateNew => '検索または新規作成...';

  @override
  String get noMatchesFound => '一致するものが見つかりません';

  @override
  String get taxonomyAddCategoryNew => '新しいカテゴリとして追加';

  @override
  String get ingredientSubstitutionsTitle => '食材の代替品';

  @override
  String get ingredientSubstitutionsSearch => '食材を検索...';

  @override
  String get ingredientSubstitutionsSearchAll => 'すべての代替品を検索';

  @override
  String get ingredientName => '食材名';

  @override
  String get ingredientNameHint => '例：ターメリック、タヒニ、味噌';

  @override
  String get ingredientBulkHint => '1行に1つの食材を入力：\n\n小麦粉2カップ\n塩小さじ1\n卵3個';

  @override
  String get viewPlans => 'プランを見る';

  @override
  String get renewsLabel => '更新日';

  @override
  String get upgradeToProUnlock => 'Proにアップグレードしてアンロック';

  @override
  String get kitchenBuddyTitle => 'キッチンバディ';

  @override
  String get kitchenBuddyCloset => 'クローゼット';

  @override
  String get kitchenBuddyShop => 'ショップ';

  @override
  String get kitchenBuddyAchievements => '実績';

  @override
  String kitchenBuddyStreakDays(int count) {
    return '$count日連続';
  }

  @override
  String get kitchenBuddyClosetEmpty => 'まだアイテムがありません！ショップをのぞいてみましょう。';

  @override
  String get kitchenBuddyShopOwnEverything => 'すべてのアイテムを持っています！';

  @override
  String get kitchenBuddyShopCheckBack => '新しいアイテムが追加されたら、また見に来てください。';

  @override
  String kitchenBuddyConfirmPurchase(String itemName) {
    return '$itemNameを購入しますか？';
  }

  @override
  String kitchenBuddyCostSummary(int price) {
    return '🪙 $priceスパイスコインを使います。';
  }

  @override
  String get kitchenBuddyBuy => '購入';

  @override
  String kitchenBuddyPurchaseSuccess(String itemName) {
    return '$itemNameを購入しました！';
  }

  @override
  String get kitchenBuddyNotEnoughCoins => 'コインが足りません';

  @override
  String kitchenBuddyRequires(String achievementName) {
    return '必要な実績：$achievementName';
  }

  @override
  String get kitchenBuddyNamingTitle => '相棒に名前をつけよう';

  @override
  String get kitchenBuddyIntroTitle => 'キッチンバディに会いましょう！';

  @override
  String get kitchenBuddyIntroDescription => 'この小さなシェフが、あなたのキッチンの相棒です。\nレシピを作ってコインを集め、着せ替えしましょう！';

  @override
  String get kitchenBuddyNameLabel => '相棒の名前';

  @override
  String get kitchenBuddyNameHint => '名前を入力…';

  @override
  String get kitchenBuddyCreate => '相棒を作成';

  @override
  String get settingsNoMatchingSettings => '一致する設定がありません';

  @override
  String get settingsSearchHint => '設定を検索...';

  @override
  String get textSizeSmall => '小';

  @override
  String get textSizeDefault => 'デフォルト';

  @override
  String get textSizeMedium => '中';

  @override
  String get textSizeLarge => '大';

  @override
  String get textSizeExtraLarge => '特大';

  @override
  String get resetDataClearedDesc => 'すべてのデータが正常にクリアされました。\n\nデフォルトのスターターレシピ10件をインポートしますか？';

  @override
  String get yesImport => 'はい、インポート';

  @override
  String get importingDefaultRecipes => 'デフォルトレシピをインポート中...';

  @override
  String get checking => '確認中...';

  @override
  String get connectedTapToManage => '接続済み • タップして管理';

  @override
  String get notConnected => '未接続';

  @override
  String get tapToSignIn => 'タップしてサインイン';

  @override
  String get noneSelected => '未選択';

  @override
  String get partialBackup => '部分バックアップ';

  @override
  String get settingsShopping => '買い物と計画';

  @override
  String get settingsManage => '管理';

  @override
  String get manageTags => 'タグを管理';

  @override
  String tagsApplied(int count) {
    return '$count個のタグを適用';
  }

  @override
  String tagsEditTitle(String name) {
    return '「$name」を編集';
  }

  @override
  String get tagsEditComingSoon => 'タグ編集は近日公開！';

  @override
  String tagsRecipeCount(int count) {
    return '$count件のレシピ';
  }

  @override
  String get communityMyPublications => 'マイ出版物';

  @override
  String get communitySearchCookbooks => 'レシピ本を検索...';

  @override
  String get communitySortRecent => '新着';

  @override
  String get communitySortPopular => '人気';

  @override
  String get communitySortMostDownloaded => 'ダウンロード数順';

  @override
  String communityNoResultsFor(String query) {
    return '「$query」の検索結果がありません';
  }

  @override
  String get communityNoCookbooksYet => 'まだレシピ本がありません';

  @override
  String get communityClearSearch => '検索をクリア';

  @override
  String get communityPublish => '公開';

  @override
  String communityByPublisher(String name) {
    return '$name作';
  }

  @override
  String communityRecipeCount(int count) {
    return '$count件のレシピ';
  }

  @override
  String get communityPublishCookbook => 'レシピ本を公開';

  @override
  String get communitySignInToPublish => '公開するにはサインイン';

  @override
  String get communitySignInToPublishMessage => 'コミュニティでレシピ本を共有するにはアカウントが必要です。';

  @override
  String get communityGoToSettings => '設定へ移動';

  @override
  String get communityNoCookbooksToPublish => '公開するレシピ本がありません';

  @override
  String get communityPublishInfo => 'レシピ本には公開に5件以上のレシピが必要です。レシピはスナップショットとして共有され、更新は同期されません。';

  @override
  String get communitySelectCookbook => '公開するレシピ本を選択';

  @override
  String communityNeedMinRecipes(int count) {
    return '公開には5件以上のレシピが必要です（現在$count件）';
  }

  @override
  String get communityPublishConfirmTitle => 'コミュニティに公開しますか？';

  @override
  String communityPublishConfirmMessage(String name, int count) {
    return '「$name」（$count件のレシピ）が公開されます。誰でも閲覧・ダウンロードできます。\n\nいつでも公開を取り消せます。';
  }

  @override
  String communityPublishSuccess(String name) {
    return '「$name」をコミュニティに公開しました！';
  }

  @override
  String get communityPublishFailed => '公開に失敗しました';

  @override
  String communityRecipeCountNeedMore(int count) {
    return '$count件のレシピ（5件以上必要）';
  }

  @override
  String get communityNoPublicationsYet => 'まだ出版物がありません';

  @override
  String get communityNoPublicationsMessage => 'レシピ本を公開してコミュニティと共有しましょう。';

  @override
  String get communityUnpublish => '公開を取り消す';

  @override
  String get communityUnpublishConfirmTitle => '公開を取り消しますか？';

  @override
  String communityUnpublishConfirmMessage(String title) {
    return '「$title」をコミュニティから削除しますか？すでにダウンロードした人のコピーは残ります。';
  }

  @override
  String communityUnpublishSuccess(String title) {
    return '「$title」の公開を取り消しました';
  }

  @override
  String get communityUnpublishFailed => '公開取り消しに失敗しました';

  @override
  String get communityRemovedByModeration => 'モデレーションにより削除されました';

  @override
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo) {
    return '$recipeCount件のレシピ、$downloadCountダウンロード、$timeAgo';
  }

  @override
  String get communityPublicationNotFound => '出版物が見つかりません';

  @override
  String get communityReport => '報告';

  @override
  String get communityReportTitle => 'このレシピ本を報告';

  @override
  String get communityReportSpam => 'スパムまたは低品質';

  @override
  String get communityReportInappropriate => '不適切なコンテンツ';

  @override
  String get communityReportStolen => '盗用・コピーされたレシピ';

  @override
  String get communityReportOther => 'その他';

  @override
  String get communityReportSuccess => '報告を送信しました。ありがとうございます！';

  @override
  String get communitySignInToReport => 'コンテンツを報告するにはサインイン';

  @override
  String get communityDownloadFailed => 'ダウンロードに失敗しました';

  @override
  String communityDownloadSuccess(String title, int count) {
    return '「$title」をダウンロード, $count件のレシピを追加！';
  }

  @override
  String communityDownloadFailedError(String error) {
    return 'ダウンロードに失敗しました：$error';
  }

  @override
  String communityDownloadCount(int count) {
    return '$countダウンロード';
  }

  @override
  String get communityDownloading => 'ダウンロード中...';

  @override
  String get communityDownloadToMyCookbooks => 'マイレシピ本にダウンロード';

  @override
  String communityPrepTime(int minutes) {
    return '$minutes分準備';
  }

  @override
  String communityCookTime(int minutes) {
    return '$minutes分調理';
  }

  @override
  String communityServingsCount(int count) {
    return '$count人分';
  }

  @override
  String communityIngredientCount(int count) {
    return '$count種の材料';
  }

  @override
  String get deleteRecipesTrashMessage => 'レシピはゴミ箱に移動されます。後で復元できます。';

  @override
  String get hintTitleExample => '例：おばあちゃんのアップルパイ';

  @override
  String get hintDescription => 'レシピの簡単な説明';

  @override
  String get hintServingsExample => '例：4';

  @override
  String get prepMin => '準備（分）';

  @override
  String get cookMin => '調理（分）';

  @override
  String get hintNotes => 'ヒント、バリエーション、保存方法...';

  @override
  String get pinchToZoomCropped => 'ピンチでズーム。トリミング部分が保存されます';

  @override
  String get pinchToZoomOrUseAsIs => 'ピンチでズームしてトリミング。またはそのまま使用';

  @override
  String get savingLabel => '保存中...';

  @override
  String get emptyHeader => '（空の見出し）';

  @override
  String get emptyIngredient => '（空の材料）';

  @override
  String get recipeUpdated => 'レシピを更新しました！';

  @override
  String get nutritionLessInfo => '情報を少なく';

  @override
  String get nutritionMoreInfo => '情報を多く';

  @override
  String scaleOriginal(String servings) {
    return 'オリジナル：$servings';
  }

  @override
  String get scaleAdjustQuantities => '材料の量を調整';

  @override
  String get scaleOriginalLabel => '1x（オリジナル）';

  @override
  String get stepWillBeRemoved => 'このステップは完全に削除されます。';

  @override
  String stepsWillBeRemoved(int count) {
    return 'これら$countステップは完全に削除されます。';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countステップ',
      one: '1ステップ',
    );
    return '$_temp0';
  }

  @override
  String get instructionsNoSteps => 'まだ手順がありません';

  @override
  String get instructionsAddStepsGuide => 'レシピのガイドとなるステップを追加';

  @override
  String get pinchToZoomPreview => 'ピンチでズーム。写真の仕上がりプレビュー';

  @override
  String ingredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count種の材料',
      one: '1種の材料',
    );
    return '$_temp0';
  }

  @override
  String get ingredientPerLineHint => '1行に1つの材料を入力：\n\n小麦粉2カップ\n塩小さじ1\n卵3個';

  @override
  String get ingredientTip => 'ヒント：1行に1つの材料を入力してください。各材料の後にEnterを押してください。';

  @override
  String get cookbookEditSubtitle => '名前変更、カバー写真';

  @override
  String get shareCookbookSubtitle => 'リンク、ファミリー、またはコミュニティ';

  @override
  String shareNamedCookbook(String name) {
    return '「$name」を共有';
  }

  @override
  String shareNamedList(String name) {
    return '「$name」を共有';
  }

  @override
  String get shareAsTextDescription => 'リストの項目をテキストで送信';

  @override
  String get oneTimeLink => 'ワンタイムリンク';

  @override
  String get oneTimeLinkDescription => '無料 • 24時間で期限切れ • 誰でもダウンロード可';

  @override
  String get familyShare => 'ファミリー共有';

  @override
  String get familyShareDescription => '家族とリアルタイム同期';

  @override
  String get postToCommunity => 'コミュニティに投稿';

  @override
  String get postToCommunityDescription => '誰でも発見・ダウンロードできるよう公開';

  @override
  String get signInToShare => '共有リンクを作成するにはサインイン';

  @override
  String get generatingLink => 'リンクを生成中...';

  @override
  String get failedToCreateLink => 'リンクの作成に失敗しました';

  @override
  String get linkCreated => 'リンクを作成しました！';

  @override
  String get expiresIn24Hours => '24時間で期限切れ';

  @override
  String get linkCopied => 'リンクをコピーしました！';

  @override
  String unlockFeature(String feature) {
    return '$featureをアンロック';
  }

  @override
  String get notNow => '今はしない';

  @override
  String get upgradeButton => 'アップグレード';

  @override
  String publishMinRecipes(int count) {
    return '公開には10件以上のレシピが必要です（現在$count件）';
  }

  @override
  String get publishConfirmTitle => 'コミュニティに投稿しますか？';

  @override
  String publishConfirmMessage(String name, int count) {
    return '「$name」（$count件のレシピ）が公開されます。誰でも閲覧・ダウンロードできます。\n\nコミュニティ → マイ出版物からいつでも削除できます。';
  }

  @override
  String get publishButton => '公開';

  @override
  String get selectCourse => 'コースを選択';

  @override
  String get selectCategory => 'カテゴリを選択';

  @override
  String get taxonomyNone => 'なし';

  @override
  String createTaxonomy(String name) {
    return '「$name」を作成';
  }

  @override
  String get addAsNewCourse => '新しいコースとして追加';

  @override
  String get addAsNewCategory => '新しいカテゴリとして追加';

  @override
  String doneWithCount(int count) {
    return '完了（$count）';
  }

  @override
  String get quickAccessEmptyAll => 'クイックアクセスのレシピがまだありません';

  @override
  String get quickAccessEmptyMealPlan => '計画された食事がありません';

  @override
  String get quickAccessEmptyPinned => '固定されたレシピがありません';

  @override
  String get quickAccessEmptyRecent => '最近のレシピがありません';

  @override
  String get importingRecipe => 'レシピをインポート中…';

  @override
  String errorWithMessage(String message) {
    return 'エラー：$message';
  }

  @override
  String get minutesPrepSuffix => '分準備';

  @override
  String get minutesCookSuffix => '分調理';

  @override
  String couldNotOpenUrl(String url) {
    return '$urlを開けませんでした';
  }

  @override
  String get familyCodeCopied => '招待コードをコピーしました！';

  @override
  String get familyCopyLink => 'リンクをコピー';

  @override
  String get familyCreate => 'ファミリーを作成';

  @override
  String get familyCreateFailed => 'ファミリーの作成に失敗しました';

  @override
  String get familyCreateTitle => 'ファミリーを作成';

  @override
  String get familyCreated => 'ファミリーを作成しました！';

  @override
  String get familyDelete => 'ファミリーを削除';

  @override
  String get familyDeleteConfirm => 'このファミリーを削除してもよろしいですか？すべてのメンバーが削除されます。';

  @override
  String get familyDeleted => 'ファミリーを削除しました';

  @override
  String get familyEnterInviteCode => '招待コードを入力';

  @override
  String get familyInvite => 'メンバーを招待';

  @override
  String get familyJoinAction => '参加';

  @override
  String get familyJoinFailed => 'ファミリーへの参加に失敗しました';

  @override
  String get familyJoinTitle => 'ファミリーに参加';

  @override
  String get familyJoinWithCode => 'コードで参加';

  @override
  String familyJoined(String familyName) {
    return '$familyNameに参加しました！';
  }

  @override
  String get familyLeave => 'ファミリーを脱退';

  @override
  String get familyLeaveAction => '脱退';

  @override
  String get familyLeaveConfirm => 'このファミリーを脱退してもよろしいですか？';

  @override
  String get familyLeft => 'ファミリーを脱退しました';

  @override
  String get familyLinkCopied => '招待リンクをコピーしました！';

  @override
  String get familyManage => 'ファミリーを管理';

  @override
  String familyMemberRemoved(String displayName) {
    return '$displayNameを削除しました';
  }

  @override
  String get familyMembers => 'メンバー';

  @override
  String familyMembersCount(int current, int max) {
    return '$max人中$current人のメンバー';
  }

  @override
  String get familyNameHint => 'ファミリー名';

  @override
  String get familyNewCodeGenerated => '新しい招待コードを生成しました';

  @override
  String get familyOwner => 'オーナー';

  @override
  String get familyRegenerateCode => 'コードを再生成';

  @override
  String get familyRemoveMember => 'メンバーを削除';

  @override
  String familyRemoveMemberConfirm(String displayName) {
    return '$displayNameをファミリーから削除しますか？';
  }

  @override
  String get familyRename => 'ファミリー名を変更';

  @override
  String familyShareMessage(String inviteCode, String shareLink) {
    return 'Recipe Spellbookのファミリーに参加してください！コード：$inviteCodeまたはこのリンクを使用：$shareLink';
  }

  @override
  String get familyShareSubject => 'Recipe Spellbookのファミリーに参加';

  @override
  String get familyShareUpgradeMessage => 'ファミリーメンバーとリアルタイムでレシピ本を共有するにはアップグレードしてください。';

  @override
  String get familySharing => 'ファミリー共有';

  @override
  String get familySharingDescription => 'レシピ本、買い物リスト、食事プランを家族と共有。';

  @override
  String get familySharingSubtitle => 'レシピ本、リスト、食事プランを共有';

  @override
  String ingredientSubstitutesFor(String ingredientName) {
    return '$ingredientNameの代替品';
  }

  @override
  String get ingredientSubstitutionsNoResults => '代替品が見つかりません';

  @override
  String ingredientSubstitutionsNotFound(String ingredientName) {
    return '$ingredientNameの代替品が見つかりません';
  }

  @override
  String get ingredientSubstitutionsTryDifferent => '別の食材を試してください';

  @override
  String get integrationsChecking => '確認中...';

  @override
  String get integrationsConnectedManage => '接続済み：タップして管理';

  @override
  String get integrationsNotConnected => '未接続';

  @override
  String get integrationsTapToSignIn => 'タップしてサインイン';

  @override
  String get nutritionCalculateFromEdit => '編集画面から計算';

  @override
  String get nutritionCaloriesAlwaysShow => '常にカロリーを表示';

  @override
  String get nutritionChartStyle => 'チャートスタイル';

  @override
  String get nutritionResetDefaults => 'デフォルトに戻す';

  @override
  String get nutritionSettingsLink => '栄養設定';

  @override
  String get nutritionTapToCalculate => 'タップして栄養素を計算';

  @override
  String get nutritionVisibleNutrients => '表示する栄養素';

  @override
  String pantryAddedStaples(int count) {
    return 'パントリーに$count個の定番を追加しました';
  }

  @override
  String get pantryClearAll => 'すべてクリア';

  @override
  String get pantryClearMessage => 'パントリーからすべての商品を削除しますか？';

  @override
  String get pantryCommonStaples => '一般的な定番';

  @override
  String get pantryEmpty => 'パントリーが空です';

  @override
  String get pantryEmptySubtitle => '常備している商品を追加してください';

  @override
  String get pantryInfoMessage => 'パントリーの商品は、レシピの材料を追加する際に買い物リストから除外されます。';

  @override
  String pantryItemCount(int count) {
    return '$count個の商品';
  }

  @override
  String get mealPlanAddTitle => '食事プランに追加';

  @override
  String get mealPlanMealLabel => '食事';

  @override
  String get mealPlanAdding => '追加中...';

  @override
  String mealPlanDateFormat(String weekday, String month, int day) {
    return '$month$day日（$weekday）';
  }

  @override
  String get splashRecipe => 'レシピ';

  @override
  String get splashSpellbook => '魔法書';

  @override
  String get splashTagline => 'あなたの料理の冒険が待っています';

  @override
  String get servingSizeHint => '例: 1カップ、100g';

  @override
  String get mainNutrients => '主要栄養素';

  @override
  String get additionalNutrients => 'その他の栄養素';

  @override
  String get onboardingWelcomeTo => 'ようこそ';

  @override
  String get onboardingAppName => 'Recipe Spellbook!';

  @override
  String get onboardingDescription => '世界中から厳選した10のレシピで始めましょう。';

  @override
  String get onboardingDeleteLater => 'あとからいつでも削除できます。';

  @override
  String get onboardingAdding => '追加中...';

  @override
  String get onboardingAddStarter => 'スターターレシピを追加';

  @override
  String get onboardingBlankCookbook => '空のクックブックで始める';

  @override
  String get onboardingBlankConfirmTitle => '空の状態で始めますか？';

  @override
  String get onboardingBlankConfirmBody => 'スターターレシピは、あとで設定からいつでも追加できます。';

  @override
  String get onboardingBlankConfirmYes => 'はい、空の状態で始めます';

  @override
  String get onboardingSpellbookAwaits => 'あなたの魔法書が待っています';

  @override
  String get onboardingYourSpellbookAwaits => 'あなたの魔法書が待っています...';

  @override
  String get onboardingSummoning => '召喚中...';

  @override
  String get onboardingBlankSpellbook => '空の魔法書で始める';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get communitySearchHint => 'レシピとレシピ本を検索';

  @override
  String get badgeNewThisWeek => '今週の新着';

  @override
  String bylineByAuthor(String author) {
    return '作成者: $author';
  }

  @override
  String countServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人分',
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
      other: '$countString件の保存',
    );
    return '$_temp0';
  }

  @override
  String countPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の写真',
    );
    return '$_temp0';
  }

  @override
  String durationPrep(String duration) {
    return '準備 $duration';
  }

  @override
  String durationCook(String duration) {
    return '調理 $duration';
  }

  @override
  String get filterHasPhotosOnly => '写真ありのみ';

  @override
  String get filterHasPhotosOnlySub => '画像のないレシピを非表示';

  @override
  String filterApply(int count) {
    return '$count件を表示';
  }

  @override
  String get filterNoMatches => '該当なし';

  @override
  String get previewSavedRecipe => '保存済み';

  @override
  String cookbookDownloadAll(int count) {
    return '全$count件のレシピをダウンロード';
  }

  @override
  String get cookbookChooseRecipes => 'レシピを選ぶ';

  @override
  String get cookbookInside => 'このレシピ本の内容';

  @override
  String cookbookSize(String size) {
    return '$size MB';
  }

  @override
  String get publicationStateLive => '公開中';

  @override
  String get publicationStatePending => '審査中';

  @override
  String publicationUpdatedAgo(String relativeTime) {
    return '$relativeTimeに更新';
  }

  @override
  String get publicationPushUpdate => '更新を公開';

  @override
  String get publicationChanged => '変更あり';

  @override
  String publicationsChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '公開後に変更されたレシピ本: $count冊',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllChanged => '変更をすべて更新';

  @override
  String publicationsUpdateAllConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count冊のレシピ本を更新しますか？',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllTitle => '公開済みのレシピ本を更新しています';

  @override
  String publicationsUpdateAllChecking(int current, int total) {
    return '変更を確認中 ($current/$total)';
  }

  @override
  String publicationsUpdateAllCurrent(int current, int total) {
    return 'レシピ本 $current/$total';
  }

  @override
  String get publicationsUpdateAllStop => '停止';

  @override
  String get publicationsUpdateAllStopping => '停止しています...';

  @override
  String get publicationsUpdateAllDone => '更新が完了しました';

  @override
  String get publicationsUpdateAllStopped => '更新を停止しました';

  @override
  String publicationsUpdateAllUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count冊を更新しました',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count冊はすでに最新です',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNoSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count冊はこのデバイスのレシピ本とリンクされていません。「更新を公開」で1冊ずつ更新してください。',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count冊を更新できませんでした:',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNotRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほかの$count冊は更新されていません。もう一度「変更をすべて更新」を実行して完了してください。',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllRateLimited => '現在コミュニティでアップロードが制限されています。残りは後でもう一度お試しください。';

  @override
  String get publicationsUpdateAllNameNotSaved => 'レシピは更新されましたが、新しい名前は保存されませんでした。';

  @override
  String get publicationsUpdateAllNothing => '更新が必要なものはありませんでした。';

  @override
  String get publicationNotRated => '評価なし';

  @override
  String get publicationStatRecipes => 'レシピ';

  @override
  String get publicationStatSaves => '保存';

  @override
  String get publicationStatRating => '評価';

  @override
  String unpublishConfirmTitle(String name) {
    return '$nameを非公開にしますか?';
  }

  @override
  String get unpublishCancel => '公開を続ける';

  @override
  String get communityKindRecipe => 'レシピ';

  @override
  String get communityKindCookbook => 'レシピ本';

  @override
  String get preparationTitle => '作り方';

  @override
  String get settingsBrowseCommunity => 'コミュニティを閲覧';

  @override
  String get settingsBrowseCommunitySubtitle => '公開レシピ本を発見';

  @override
  String get settingsCommunity => 'コミュニティ';

  @override
  String get settingsFamily => 'ファミリー';

  @override
  String get settingsIntegrations => '連携';

  @override
  String get settingsMyPublications => 'マイ出版物';

  @override
  String get settingsMyPublicationsSubtitle => '公開したレシピ本を管理';

  @override
  String get settingsShoppingPlanning => '買い物と計画';

  @override
  String shoppingAddCountItems(int count) {
    return '$count個の商品を追加';
  }

  @override
  String get shoppingAddIngredient => '材料を追加';

  @override
  String shoppingAddedItemName(String name) {
    return '「$name」を追加しました';
  }

  @override
  String shoppingAddedNotFound(int added, int failed) {
    return '$added個追加、$failed個見つかりません';
  }

  @override
  String shoppingAddingTo(String provider) {
    return '$providerに追加中…';
  }

  @override
  String get shoppingCamera => 'カメラ';

  @override
  String shoppingCheckedItemsCount(int count) {
    return 'チェック済み商品（$count）';
  }

  @override
  String shoppingCouldNotAccessSource(String source) {
    return '$sourceにアクセスできませんでした';
  }

  @override
  String shoppingCountAdded(int count) {
    return '$count個追加済み';
  }

  @override
  String shoppingCreatingListOn(String provider) {
    return '$providerにリストを作成中…';
  }

  @override
  String shoppingCurrentOfTotal(int current, int total) {
    return '$total個中$current個の商品';
  }

  @override
  String shoppingDeleteListConfirm(String name) {
    return '「$name」を削除してもよろしいですか？';
  }

  @override
  String shoppingErrorReadingImage(String error) {
    return '画像の読み取りエラー：$error';
  }

  @override
  String shoppingExportFailed(String error) {
    return 'エクスポートに失敗しました：$error';
  }

  @override
  String shoppingExportTitle(String name) {
    return '「$name」をエクスポート';
  }

  @override
  String get shoppingFamilyShare => 'ファミリー共有';

  @override
  String get shoppingFamilyShareSubtitle => '家族またはワンタイムリンクでリストを共有';

  @override
  String get shoppingFromPhoto => '写真から';

  @override
  String get shoppingFromText => 'テキストから';

  @override
  String get shoppingGallery => 'ギャラリー';

  @override
  String get shoppingImportItems => '商品をインポート';

  @override
  String get shoppingImportShoppingList => '買い物リストをインポート';

  @override
  String get shoppingImportTextHint => '小麦粉2カップ\n鶏胸肉\n牛ひき肉450g\n牛乳\n...';

  @override
  String get shoppingImportedList => 'インポートしたリスト';

  @override
  String get shoppingIngredientHint => '例：鶏胸肉、オリーブオイル';

  @override
  String get shoppingIngredientName => '材料名';

  @override
  String shoppingIngredientsAvailable(int count) {
    return '$count種の材料が利用可能';
  }

  @override
  String shoppingItemsAddedCount(int count) {
    return '$count個の商品を追加しました';
  }

  @override
  String get shoppingItemsAddedSuccess => '商品を追加しました！';

  @override
  String shoppingItemsCopiedToClipboard(int count) {
    return '$count個の商品をクリップボードにコピーしました';
  }

  @override
  String shoppingItemsInCart(int count, String provider) {
    return '$providerのカートに$count個の商品';
  }

  @override
  String shoppingItemsOnInstacartList(int count) {
    return 'Instacartリストに$count個の商品';
  }

  @override
  String get shoppingJustAdded => '追加したばかり';

  @override
  String shoppingListCopiedOpening(String name) {
    return 'リストをコピーしました！$nameを開いています...';
  }

  @override
  String get shoppingListReady => '買い物リストの準備ができました！';

  @override
  String shoppingNotFoundItems(String items) {
    return '見つかりません：$items';
  }

  @override
  String get shoppingOneItemPerLine => '1行に1商品';

  @override
  String get shoppingPartiallyAdded => '部分的に追加';

  @override
  String get shoppingProviderConnected => '接続済み';

  @override
  String get shoppingRemoveFromList => 'リストから削除';

  @override
  String get shoppingStartTyping => '入力を始めると候補が表示されます';

  @override
  String get shoppingTapToAddToCart => 'タップしてカートに直接追加';

  @override
  String get shoppingTapToCreateShoppableList => 'タップして買い物リストを作成';

  @override
  String get swipeToSwitch => 'スワイプしてセクションを切り替え';

  @override
  String get syncFailed => '同期に失敗しました';

  @override
  String get syncPhotosStuck => '写真をアップロードできません';

  @override
  String get syncPhotosStuckDetail => 'レシピは同期済みですが、一部の写真を今はアップロードできません。自動的に再試行します。';

  @override
  String get syncHealthSharedPush => '共有レシピ本への変更はまだ送信されていません。次の同期で送信されます。';

  @override
  String get syncHealthSharedPull => '共有レシピ本とリストを更新できませんでした。次の同期で再試行します。';

  @override
  String get syncHealthPantry => 'パントリーを同期できませんでした。次の同期で再試行します。';

  @override
  String syncSuccess(int pushed, int pulled) {
    return '同期完了：$pushed件プッシュ、$pulled件プル';
  }

  @override
  String get textSizePreview => 'プレビュー';

  @override
  String get transferDeviceDesktop => 'パソコン';

  @override
  String get transferDeviceMobileApp => 'モバイルアプリ';

  @override
  String get transferDeviceThisDevice => 'このデバイス';

  @override
  String transferExplanation(String currentDevice, String targetDevice) {
    return '$currentDeviceから$targetDeviceへすべてのレシピ、レシピ本、食事プランを移動します。これは一度きりのコピーであり、同期ではありません。';
  }

  @override
  String transferImportedSuccess(int count) {
    return '$count個のアイテムを正常にインポートしました。';
  }

  @override
  String get transferOr => 'または';

  @override
  String transferReceiveOn(String device) {
    return '$deviceで受信';
  }

  @override
  String transferSendFrom(String device) {
    return '$deviceから送信';
  }

  @override
  String transferSendSubtitle(String device) {
    return '$deviceが受信するためのコードを生成';
  }

  @override
  String get importGuidesTitle => 'インポートガイド';

  @override
  String get importGuidesOpenInBrowser => 'ガイドをブラウザで開く';

  @override
  String get importGuideHeroTitle => 'どこからでもレシピを取り込む';

  @override
  String get importGuideHeroSubtitle => '下のガイドをタップしてスクリーンショット付きの手順を確認。';

  @override
  String get importGuideQuickTipLabel => 'ヒント';

  @override
  String get importGuideQuickTipText => 'いちばん早い方法は？レシピのリンクをコピーして、Recipe Spellbookに共有することです。ほぼすべてのアプリで使えます。';

  @override
  String get importGuideWebButton => 'ウェブ';

  @override
  String get importGuideFollowInBrowser => 'ブラウザで手順を確認';

  @override
  String get importGuideTagPopular => '人気';

  @override
  String get importGuideTagEasiest => '最も簡単';

  @override
  String get importGuideDifficultyEasy => '簡単';

  @override
  String get importGuideDifficultyMedium => '普通';

  @override
  String get importGuideTime15Sec => '15秒';

  @override
  String get importGuideTime30Sec => '30秒';

  @override
  String get importGuideTime1Min => '1分';

  @override
  String get importGuideTime2To5Min => '2〜5分';

  @override
  String importGuideStepsCount(int count) {
    return '$countステップ';
  }

  @override
  String get importGuideCategorySocial => 'ソーシャルメディア';

  @override
  String get importGuideCategoryWebsites => 'ウェブサイト';

  @override
  String get importGuideCategoryPhotos => '写真とファイル';

  @override
  String get importGuideCategoryOtherApps => '他のレシピアプリ';

  @override
  String get importGuideCategoryAi => 'AIインポート';

  @override
  String get importGuideTagNew => '新機能';

  @override
  String get importGuideScreenshotNeeded => 'スクリーンショットが必要';

  @override
  String get importGuideGifNeeded => 'GIFが必要';

  @override
  String get importGuideVideoNeeded => '動画が必要';

  @override
  String get importGuideInstagramTitle => 'Instagram';

  @override
  String get importGuideInstagramSubtitle => 'リール、投稿、ストーリーからインポート';

  @override
  String get importGuideInstagramStep1Title => 'レシピの投稿またはリールを見つける';

  @override
  String get importGuideInstagramStep1Desc => 'Instagramを開いて保存したいレシピを見つけます。フィード投稿、リール、カルーセルで動作します。';

  @override
  String get importGuideInstagramStep2Title => '共有ボタンをタップ';

  @override
  String get importGuideInstagramStep2Desc => '投稿の下にある紙飛行機アイコン（共有）をタップします。';

  @override
  String get importGuideInstagramStep3Title => 'Recipe Spellbookに共有';

  @override
  String get importGuideInstagramStep3Desc => 'アプリの列をスクロールしてRecipe Spellbookをタップ。表示されない場合は「その他」をタップしてリストから探してください。';

  @override
  String get importGuideInstagramStep3Tip => 'リンクをコピーし、アプリで + をタップして貼り付けることもできます。';

  @override
  String get importGuideInstagramStep4Title => '抽出されたレシピを確認';

  @override
  String get importGuideInstagramStep4Desc => 'AIがキャプション、ハッシュタグ、画像内のテキストを読み取ってレシピを作成します。材料と手順を確認して保存。';

  @override
  String get importGuideInstagramStep5Title => 'レシピ本を選んで保存';

  @override
  String get importGuideInstagramStep5Desc => '保存先のレシピ本を選び、タグを追加して保存をタップ。完了！';

  @override
  String get importGuideTiktokTitle => 'TikTok';

  @override
  String get importGuideTiktokSubtitle => '料理動画からレシピを保存';

  @override
  String get importGuideTiktokStep1Title => 'レシピのTikTokを見つける';

  @override
  String get importGuideTiktokStep1Desc => 'TikTokを開いて保存したい料理動画を見つけます。';

  @override
  String get importGuideTiktokStep2Title => '共有矢印をタップ';

  @override
  String get importGuideTiktokStep2Desc => '動画の右側にある矢印アイコンをタップします。';

  @override
  String get importGuideTiktokStep3Title => '「リンクをコピー」を選択するか直接共有';

  @override
  String get importGuideTiktokStep3Desc => '「リンクをコピー」をタップしてRecipe Spellbookに貼り付けるか、共有オプションからRecipe Spellbookを見つけてください。';

  @override
  String get importGuideTiktokStep3Tip => 'TikTokでは「リンクをコピー」が最も確実な方法です。';

  @override
  String get importGuideTiktokStep4Title => 'Recipe Spellbookにリンクを貼り付け';

  @override
  String get importGuideTiktokStep4Desc => 'Recipe Spellbookを開き、＋をタップして「ウェブサイト/リンクから」を選び、TikTokのURLを貼り付けます。';

  @override
  String get importGuideTiktokStep5Title => '確認して保存';

  @override
  String get importGuideTiktokStep5Desc => 'AIが動画の説明とコメントからレシピを抽出します。確認してレシピ本に保存。';

  @override
  String get importGuideYoutubeTitle => 'YouTube';

  @override
  String get importGuideYoutubeSubtitle => '料理チャンネルとショートからインポート';

  @override
  String get importGuideYoutubeStep1Title => 'レシピ動画を見つける';

  @override
  String get importGuideYoutubeStep1Desc => 'YouTubeを開いて料理動画を見つけます。通常の動画、ショート、ライブストリームのリプレイで動作します。';

  @override
  String get importGuideYoutubeStep2Title => '共有をタップ';

  @override
  String get importGuideYoutubeStep2Desc => '動画タイトルの下にある共有ボタンをタップします。';

  @override
  String get importGuideYoutubeStep3Title => 'リンクをコピーまたはアプリに共有';

  @override
  String get importGuideYoutubeStep3Desc => '「リンクをコピー」をタップするか、共有シートからRecipe Spellbookを見つけてください。';

  @override
  String get importGuideYoutubeStep3Tip => '多くのYouTubeクリエイターは、動画の説明にレシピ全文を掲載しています。そのため、より正確に抽出できます。';

  @override
  String get importGuideYoutubeStep4Title => '貼り付けてインポート';

  @override
  String get importGuideYoutubeStep4Desc => 'Recipe Spellbookで＋ > 「ウェブサイト/リンクから」をタップして貼り付け。AIが動画の説明から材料と手順を読み取ります。';

  @override
  String get importGuidePinterestTitle => 'Pinterest';

  @override
  String get importGuidePinterestSubtitle => 'ピンしたレシピをレシピ本に保存';

  @override
  String get importGuidePinterestStep1Title => 'レシピのピンを開く';

  @override
  String get importGuidePinterestStep1Desc => 'レシピのピンをタップして開きます。ほとんどのピンは元のレシピサイトにリンクしています。';

  @override
  String get importGuidePinterestStep2Title => '元のリンクをタップ';

  @override
  String get importGuidePinterestStep2Desc => 'ピンの上部または下部にあるリンクをタップして元のレシピページにアクセスします。';

  @override
  String get importGuidePinterestStep2Tip => 'ピンにソースリンクがない場合は、下の共有方法をお試しください。';

  @override
  String get importGuidePinterestStep3Title => 'ウェブサイトURLをコピー';

  @override
  String get importGuidePinterestStep3Desc => 'レシピサイトがブラウザで開いたら、アドレスバーからURLをコピーします。';

  @override
  String get importGuidePinterestStep4Title => 'Recipe Spellbookにインポート';

  @override
  String get importGuidePinterestStep4Desc => '＋ > 「ウェブサイト/リンクから」をタップしてURLを貼り付けると、レシピが自動的に抽出されます。';

  @override
  String get importGuideWebsiteTitle => 'レシピサイト';

  @override
  String get importGuideWebsiteSubtitle => 'AllRecipes、Food Network、BBC、ブログなど';

  @override
  String get importGuideWebsiteStep1Title => 'レシピページを開く';

  @override
  String get importGuideWebsiteStep1Desc => 'AllRecipes、Food Network、BBC Good Food、Serious Eats、NYT Cookingなど、または任意のフードブログのレシピにアクセスします。';

  @override
  String get importGuideWebsiteStep2Title => 'URLをコピー';

  @override
  String get importGuideWebsiteStep2Desc => 'アドレスバーをタップしてレシピの完全なURLをコピーします。';

  @override
  String get importGuideWebsiteStep3Title => 'Recipe Spellbookで＋をタップ';

  @override
  String get importGuideWebsiteStep3Desc => 'アプリを開いて＋ボタンをタップして新しいレシピの追加を開始します。';

  @override
  String get importGuideWebsiteStep4Title => '「ウェブサイト/リンクから」を選択';

  @override
  String get importGuideWebsiteStep4Desc => 'ウェブサイトインポートオプションを選択し、コピーしたURLを貼り付けます。';

  @override
  String get importGuideWebsiteStep5Title => '確認して保存';

  @override
  String get importGuideWebsiteStep5Desc => '抽出されたレシピを確認し、「インポート」をタップしてレシピ本に保存します。';

  @override
  String get importGuideWebsiteStep5Tip => '10,000以上のレシピサイトに対応。抽出に失敗した場合は「テキストから」の方法をお試しください。';

  @override
  String get importGuidePhotoTitle => '写真 / カメラ';

  @override
  String get importGuidePhotoSubtitle => '本、雑誌、手書きカードからレシピをスキャン';

  @override
  String get importGuidePhotoStep1Title => 'レシピを撮影';

  @override
  String get importGuidePhotoStep1Desc => '料理本、雑誌のページ、または手書きのレシピカードの鮮明で明るい写真を撮ります。すべてのテキストが読めることを確認してください。';

  @override
  String get importGuidePhotoStep1Tip => '最良の結果を得るには：良い照明、手ブレ防止、レシピ全体がフレーム内に。影を避けてください。';

  @override
  String get importGuidePhotoStep2Title => '+ をタップして「ページや写真を読み取る」';

  @override
  String get importGuidePhotoStep2Desc => 'Recipe Spellbook を開き、+ をタップして「ページや写真を読み取る」を選びます。';

  @override
  String get importGuidePhotoStep3Title => 'AIがテキストをスキャン';

  @override
  String get importGuidePhotoStep3Desc => 'OCR技術が写真のテキストを読み取り、AIがタイトル、材料、手順を適切に分離します。';

  @override
  String get importGuidePhotoStep4Title => '確認してエラーを修正';

  @override
  String get importGuidePhotoStep4Desc => '抽出されたレシピを確認します。OCRは時々文字を誤読します。たとえば「1/2」が「1l2」になることがあります。エラーを修正して保存。';

  @override
  String get importGuidePhotoStep4Tip => '手書きのレシピも対応していますが、印刷されたテキストが最良の結果を得られます。';

  @override
  String get importGuidePdfTitle => 'PDFドキュメント';

  @override
  String get importGuidePdfSubtitle => 'PDF料理本やダウンロードからインポート';

  @override
  String get importGuidePdfStep1Title => 'レシピPDFを用意';

  @override
  String get importGuidePdfStep1Desc => 'ダウンロードしたレシピPDF、電子書籍の料理本、スキャンした文書、またはメールで共有されたPDFで動作します。';

  @override
  String get importGuidePdfStep2Title => '+ をタップして「ファイルを読み込む」';

  @override
  String get importGuidePdfStep2Desc => 'Recipe Spellbook を開き、+ をタップして「ファイルを読み込む」を選びます。';

  @override
  String get importGuidePdfStep3Title => 'レシピを選ぶ';

  @override
  String get importGuidePdfStep3Desc => 'PDF で見つかったすべてのレシピが一覧に表示されます。不要なものはチェックを外してください。';

  @override
  String get importGuidePdfStep4Title => '確認して保存';

  @override
  String get importGuidePdfStep4Desc => 'PDFからレシピが抽出されます。材料と手順を確認してレシピ本に保存。';

  @override
  String get importGuideTextTitle => 'テキスト / 貼り付け';

  @override
  String get importGuideTextSubtitle => 'メッセージ、メール、メモからレシピを貼り付け';

  @override
  String get importGuideTextStep1Title => 'レシピテキストをコピー';

  @override
  String get importGuideTextStep1Desc => 'テキストメッセージ、メール、メモアプリ、WhatsApp、その他どこからでもレシピテキストをコピーします。';

  @override
  String get importGuideTextStep2Title => '+ をタップして「レシピの文章を貼り付ける」';

  @override
  String get importGuideTextStep2Desc => 'Recipe Spellbook を開き、+ をタップして「レシピの文章を貼り付ける」を選びます。';

  @override
  String get importGuideTextStep3Title => 'レシピを貼り付け';

  @override
  String get importGuideTextStep3Desc => 'コピーした文章を入力欄に貼り付けます。アプリがタイトル、材料、手順に分けます。';

  @override
  String get importGuideTextStep3Tip => '書式がなくても使えます。「材料」「作り方」などの見出しがあると、より正確になります。';

  @override
  String get importGuideTextStep4Title => '確認して保存';

  @override
  String get importGuideTextStep4Desc => '解析されたレシピを確認し、調整して保存します。';

  @override
  String get importGuideAiTitle => 'AI（ChatGPT、Claudeなど）';

  @override
  String get importGuideAiSubtitle => 'AIでレシピを生成して即座にインポート';

  @override
  String get importGuideAiStep1Title => 'AIインポートを開く';

  @override
  String get importGuideAiStep1Desc => '+ をタップしてレシピを追加し、「AI（ChatGPT、Claudeなど）」を選びます。';

  @override
  String get importGuideAiStep2Title => 'プロンプトをコピーする';

  @override
  String get importGuideAiStep2Desc => 'プロンプトコピーボタンをタップします。次にお好みのAI, ChatGPT、Claude、Geminiなど, を開いてプロンプトを貼り付けます。';

  @override
  String get importGuideAiStep3Title => 'AIの回答をコピーする';

  @override
  String get importGuideAiStep3Desc => 'AIがJSON形式でレシピを生成します。回答全体をコピーします。';

  @override
  String get importGuideAiStep4Title => 'Recipe Spellbookに貼り付ける';

  @override
  String get importGuideAiStep4Desc => 'Recipe Spellbookに戻り、貼り付けボタンをタップしてから「プレビュー」をタップして解析されたレシピを確認します。';

  @override
  String get importGuideAiStep5Title => 'プレビューとインポート';

  @override
  String get importGuideAiStep5Desc => 'すべてが正しいか確認し、「インポート」をタップしてレシピをクックブックに保存します。';

  @override
  String get importGuideOtherAppsTitle => '他のレシピアプリ';

  @override
  String get importGuideOtherAppsSubtitle => 'レシピを書き出せるアプリならどれでも';

  @override
  String get importGuideOtherAppsStep1Title => '現在のアプリからエクスポート';

  @override
  String get importGuideOtherAppsStep1Desc => 'ほとんどのレシピアプリはJSON、HTML、またはテキストへのエクスポートに対応しています。設定 > エクスポートまたはバックアップを確認してください。';

  @override
  String get importGuideOtherAppsStep1Tip => 'JSON が最も多くの情報を残せます。HTML、PDF、Word、プレーンテキストも使えます。書き出し機能がないアプリの場合は、レシピの文章をコピーして「レシピの文章を貼り付ける」を使ってください。';

  @override
  String get importGuideOtherAppsStep2Title => 'ファイルをデバイスに保存';

  @override
  String get importGuideOtherAppsStep2Desc => 'エクスポートしたファイルをメール、クラウドストレージ、またはファイル転送方法でスマートフォンに保存または転送します。';

  @override
  String get importGuideOtherAppsStep3Title => '設定からインポート';

  @override
  String get importGuideOtherAppsStep3Desc => 'Recipe Spellbook で + をタップし、「ファイルを読み込む」を選んで、書き出したファイルを選択します。';

  @override
  String get importGuideOtherAppsStep4Title => 'レシピを確認';

  @override
  String get importGuideOtherAppsStep4Desc => 'レシピは開いているレシピ本に入ります。あとで別のレシピ本に移せます。';

  @override
  String get importGuideDeviceTransferTitle => 'デバイス転送';

  @override
  String get importGuideDeviceTransferSubtitle => 'コードを使ってレシピを新しい端末にコピー';

  @override
  String get importGuideDeviceTransferStep1Title => '古いデバイスで転送を開く';

  @override
  String get importGuideDeviceTransferStep1Desc => '古い端末でサインインし、設定の「データ転送」を開いて「このデバイスにレシピがある」を選びます。';

  @override
  String get importGuideDeviceTransferStep2Title => '転送コードを取得';

  @override
  String get importGuideDeviceTransferStep2Desc => '6文字のコードが表示されます。15分間有効です。';

  @override
  String get importGuideDeviceTransferStep3Title => '新しいデバイスでコードを入力';

  @override
  String get importGuideDeviceTransferStep3Desc => '新しい端末で設定の「データ転送」を開き、「これが新しいデバイス」を選んでコードを入力します。こちらの端末にアカウントは不要です。';

  @override
  String get importGuideDeviceTransferStep4Title => 'レシピが転送されました！';

  @override
  String get importGuideDeviceTransferStep4Desc => 'すべてのレシピ、レシピ本、買い物リスト、食事プランが新しいデバイスに転送されます。';

  @override
  String get importGuideDeviceTransferStep4Tip => '有料アカウントをお持ちですか？新しいデバイスでサインインするだけで自動的に同期されます。';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqHeroTitle => 'よくある質問';

  @override
  String get faqHeroSubtitle => 'よく使う機能の回答とステップバイステップガイドをご覧ください。';

  @override
  String get faqHowToGuides => 'ハウツーガイド';

  @override
  String get faqCommonQuestions => 'よくある質問';

  @override
  String get faqSeeHowTo => 'ハウツーガイドを見る';

  @override
  String faqStepsCount(int count) {
    return '$countステップ';
  }

  @override
  String get faqAddHeadersTitle => 'ヘッダーの追加方法';

  @override
  String get faqAddHeadersSubtitle => 'レシピの材料と手順をセクションに整理する';

  @override
  String get faqAddHeadersStep1Title => 'レシピエディターを開く';

  @override
  String get faqAddHeadersStep1Desc => 'レシピを開き、編集アイコンをタップします。';

  @override
  String get faqAddHeadersStep2Title => 'ヘッダーを追加する';

  @override
  String get faqAddHeadersStep2Desc => '「ヘッダーを追加」ボタンをタップして、セクションヘッダーを挿入します。';

  @override
  String get faqAddHeadersStep3Title => 'ヘッダーメニューを開く';

  @override
  String get faqAddHeadersStep3Desc => 'ヘッダーの横にある三点メニュー（⋮）をタップして、その他のオプションを表示します。';

  @override
  String get faqAddHeadersStep4Title => 'ヘッダーの順序を変更する';

  @override
  String get faqAddHeadersStep4Desc => '「並び替え」をタップして順序を変更します。≡ハンドルをドラッグしてヘッダーを上下に移動できます。';

  @override
  String get faqAddHeadersStep4Tip => '左側の≡（二本線）ハンドルを長押しして、ヘッダーをドラッグできます。';

  @override
  String get faqAddHeadersStep5Title => '変更を保存する';

  @override
  String get faqAddHeadersStep5Desc => '保存ボタンをタップして、新しいヘッダーを保存します。';

  @override
  String get faqAddHeadersStep6Title => '完了！';

  @override
  String get faqAddHeadersStep6Desc => 'レシピにヘッダー付きの整理されたセクションが追加されました。';

  @override
  String get faqAddSublinkedTitle => 'サブリンクレシピの追加方法';

  @override
  String get faqAddSublinkedSubtitle => '関連レシピをリンクしてすぐにアクセス';

  @override
  String get faqAddSublinkedStep1Title => 'レシピエディターを開く';

  @override
  String get faqAddSublinkedStep1Desc => 'レシピを開き、編集アイコンをタップします。';

  @override
  String get faqAddSublinkedStep2Title => 'メニューを開く';

  @override
  String get faqAddSublinkedStep2Desc => '編集画面で三点メニュー（⋮）をタップします。';

  @override
  String get faqAddSublinkedStep3Title => '「レシピをリンク」をタップ';

  @override
  String get faqAddSublinkedStep3Desc => 'メニューから「レシピをリンク」を選択します。';

  @override
  String get faqAddSublinkedStep4Title => 'リンクするレシピを選ぶ';

  @override
  String get faqAddSublinkedStep4Desc => 'リンクしたいレシピ（例：ピザ生地）の横にあるリンクアイコンをタップします。';

  @override
  String get faqAddSublinkedStep5Title => '変更を保存する';

  @override
  String get faqAddSublinkedStep5Desc => '保存アイコンをタップして、リンクされたレシピを保存します。';

  @override
  String get faqAddSublinkedStep6Title => '完了！';

  @override
  String get faqAddSublinkedStep6Desc => 'リンクされたレシピがレシピ内に表示され、タップして閲覧できます。';

  @override
  String get faqWhatAreHeadersTitle => 'ヘッダーとは？';

  @override
  String get faqWhatAreHeadersSubtitle => 'レシピをセクションに整理';

  @override
  String get faqWhatAreHeadersAnswer => 'ヘッダーを使うと、レシピの材料や手順をセクションに分けることができます。例えば、ピザのレシピで「ソース」「生地」「トッピング」のように別々のセクションを作れます。長いレシピがとても見やすくなります。';

  @override
  String get faqWhatAreSublinkedTitle => 'サブリンクレシピとは？';

  @override
  String get faqWhatAreSublinkedSubtitle => '関連レシピを繋げる';

  @override
  String get faqWhatAreSublinkedAnswer => 'サブリンクレシピを使うと、関連するレシピ同士をリンクできます。例えば、マルゲリータピザのレシピからピザ生地のレシピにリンクできます。メインレシピを表示中にリンクされたレシピをタップすると、すぐに移動できます。検索は不要です。';

  @override
  String get faqMacroCalcTitle => 'マクロ計算機の使い方';

  @override
  String get faqMacroCalcSubtitle => 'レシピのカロリーとマクロを自動計算';

  @override
  String get faqMacroCalcStep1Title => 'レシピを開く';

  @override
  String get faqMacroCalcStep1Desc => '任意のレシピを開き、栄養セクションまでスクロールします。';

  @override
  String get faqMacroCalcStep2Title => 'タップして計算';

  @override
  String get faqMacroCalcStep2Desc => '空の栄養セクションをタップして計算機を開きます。「タップして計算」と表示されています。';

  @override
  String get faqMacroCalcStep3Title => '自動分析';

  @override
  String get faqMacroCalcStep3Desc => '計算機が材料をUSDA食品データベースと自動的に照合し、カロリー、タンパク質、炭水化物、脂質などを計算します。';

  @override
  String get faqMacroCalcStep4Title => '手動入力';

  @override
  String get faqMacroCalcStep4Desc => '「手動入力」をタップして、自分で栄養値を編集できます。';

  @override
  String get faqMacroCalcStep5Title => '食材のマッチングを確認';

  @override
  String get faqMacroCalcStep5Desc => '下にスクロールして、各食材がUSDA食品とどうマッチしたか確認します。リンクされたレシピは独自の栄養データを使用します。';

  @override
  String get faqMacroCalcStep5Tip => 'リンクレシピとは？FAQの「リンクレシピとは？」をご覧ください！';

  @override
  String get faqMacroCalcStep6Title => 'USDAデータベースを検索';

  @override
  String get faqMacroCalcStep6Desc => '食材をタップしてUSDAデータベースでより良いマッチを検索できます。';

  @override
  String get faqMacroCalcStep7Title => 'リンクレシピの栄養';

  @override
  String get faqMacroCalcStep7Desc => '他のレシピにリンクされた食材は、リンク先の栄養データを表示します。スケールを調整できます。';

  @override
  String get faqMacroCalcStep8Title => '結果を保存';

  @override
  String get faqMacroCalcStep8Desc => '保存をタップして栄養データを保存します。マクロがグラフと1食あたりの詳細とともにレシピに表示されます。';

  @override
  String get faqMacroCalcStep9Title => '表示をカスタマイズ';

  @override
  String get faqMacroCalcStep9Desc => '設定 > 栄養表示で、表示する栄養素とグラフの表示方法を選択できます。';

  @override
  String get faqWhatIsMacroCalcTitle => 'マクロ計算機とは？';

  @override
  String get faqWhatIsMacroCalcSubtitle => 'レシピの栄養自動推定';

  @override
  String get faqWhatIsMacroCalcAnswer => 'マクロ計算機は、各材料をUSDA食品データベースと照合して、レシピの栄養成分を自動的に推定します。カロリー、タンパク質、炭水化物、脂質、食物繊維、糖質、ナトリウムなどを1食あたりで計算します。各レシピの栄養セクションにあります。';

  @override
  String get faqImportFailedTitle => 'インポートが失敗したのはなぜ？';

  @override
  String get faqImportFailedSubtitle => '一般的な原因と解決方法';

  @override
  String get faqImportFailedAnswer => 'インポートが失敗する理由はいくつかあります：\n\n• ウェブサイトが自動アクセスをブロックしている可能性があります。レシピのテキストをコピーして、テキストインポートをお試しください。\n• リンクが期限切れまたは非公開の可能性があります。公開リンクであることを確認してください。\n• 一部のサイトは解析が難しい形式を使用しています。代替としてAIインポートをお試しください。\n• インターネット接続を確認して、再度お試しください。';

  @override
  String get faqDeviceTransferTitle => '他のデバイスからインポートできますか？';

  @override
  String get faqDeviceTransferSubtitle => 'スマートフォンやタブレット間でレシピを転送';

  @override
  String get faqDeviceTransferAnswer => 'はい！設定 > データ > デバイス間転送の「デバイス間転送」機能を使用してください。古いデバイスでコードを生成し、新しいデバイスで入力します。すべてのレシピ、クックブック、画像が転送されます。';

  @override
  String get themeFrost => 'フロスト';

  @override
  String get themeEmber => 'エンバー';

  @override
  String get themeSpring => 'スプリング';

  @override
  String get themeAlchemist => 'アルケミスト';

  @override
  String get themeMatcha => '抹茶';

  @override
  String get themeCustom => 'カスタム';

  @override
  String get communitySortTopRated => '高評価順';

  @override
  String get communityHasImages => '画像あり';

  @override
  String get communityListView => 'リスト表示';

  @override
  String get communityGridView => 'グリッド表示';

  @override
  String get communityDownloadOptions => 'ダウンロードオプション';

  @override
  String communityDownloadWithImages(String size) {
    return '画像付き ($size)';
  }

  @override
  String communityDownloadImagesIncluded(int count) {
    return '$count枚の画像を含む';
  }

  @override
  String get communityDownloadTextOnly => 'テキストのみ';

  @override
  String get communityDownloadTextOnlySubtitle => '高速ダウンロード、画像なし';

  @override
  String get communityTapToPreview => 'レシピをタップしてプレビュー';

  @override
  String communityImageCountLabel(int count) {
    return '$count枚の画像';
  }

  @override
  String get communityYourRating => 'あなたの評価：';

  @override
  String get communityRateThis => 'このクックブックを評価：';

  @override
  String communityDownloadingImages(int current, int total) {
    return '画像をダウンロード中... $current/$total';
  }

  @override
  String get communityViewFullRecipe => 'レシピ全体を表示';

  @override
  String communityMoreIngredients(int count) {
    return '+ $count個';
  }

  @override
  String communityStepCount(int count) {
    return '$countステップ';
  }

  @override
  String get communityNotes => 'メモ';

  @override
  String get communityStatPrep => '下準備';

  @override
  String get communityStatCook => '調理';

  @override
  String get communityStatTotal => '合計';

  @override
  String get communityStatServings => '人前';

  @override
  String communityStepDuration(int minutes) {
    return '$minutes分';
  }

  @override
  String get communityEditPublication => '公開を編集';

  @override
  String get communityEditDescription => '説明';

  @override
  String get communityEditDescriptionHint => 'このクックブックについて教えてください...';

  @override
  String get communityEditTags => 'タグ';

  @override
  String get communityEditSuccess => '公開情報を更新しました！';

  @override
  String get communityEditFailed => '公開情報の更新に失敗しました';

  @override
  String get communityNoRatingsYet => 'まだ評価がありません';

  @override
  String get communityStatusPublished => '公開中';

  @override
  String get communityStatusUnderReview => '審査中';

  @override
  String get communityStatusRemoved => '削除済み';

  @override
  String get communityUnderReview => 'このクックブックはモデレーションチームによる審査中です。';

  @override
  String get communityPublishPreparing => 'クックブックを準備中...';

  @override
  String communityPublishUploading(int current, int total) {
    return '画像をアップロード中 ($current/$total)';
  }

  @override
  String get communityPublishPublishing => 'コミュニティに公開中...';

  @override
  String get communityPublishBackground => 'この画面を離れても大丈夫です。公開はバックグラウンドで続行されます。';

  @override
  String get communityPublishDone => '公開完了！';

  @override
  String communityPublishImagesSkipped(int count) {
    return '$count枚の画像がスキップされました（モデレーションにより拒否）';
  }

  @override
  String communityPublishRejected(int count) {
    return '$count件がモデレーションにより拒否';
  }

  @override
  String get communityConfigurePublication => '公開設定';

  @override
  String get communityPublishTitle => 'タイトル';

  @override
  String get communityPublishTitleHint => 'クックブックのタイトル';

  @override
  String get communityPublishDescription => '説明';

  @override
  String get communityPublishDescriptionHint => 'このクックブックについて教えてください...';

  @override
  String get communityPublishTags => 'タグ';

  @override
  String get communityPublishIncludeImages => '画像を含める';

  @override
  String get communityPublishIncludeImagesSubtitle => 'このクックブックにレシピ画像をアップロードします。画像は安全性チェックされます。';

  @override
  String get communityPublishSummary => '概要';

  @override
  String communityPublishRecipesSummary(int count) {
    return '$count個のレシピ';
  }

  @override
  String get communityPublishImagesWillUpload => '画像がアップロードされます';

  @override
  String get communityPublishTextOnlyNoImages => 'テキストのみ（画像なし）';

  @override
  String get communityPublishTryAgain => '再試行';

  @override
  String communityPublishUploadInProgress(int current, int total) {
    return '公開中... ($current/$total枚の画像)';
  }

  @override
  String get surpriseMeTitle => 'おまかせ！';

  @override
  String get surpriseMeSubtitle => '何を作ろう？';

  @override
  String get hintNutritionCalculator => 'ご存知ですか？栄養アイコンをタップすると、レシピの栄養価を自動計算できます。';

  @override
  String get hintCookingScreen => 'クッキングモードを試そう！レシピの「調理」をタップして、ハンズフリーでステップごとの手順を確認。';

  @override
  String get hintIngredientHeaders => 'ヒント：材料に「:」で終わる行を入力すると、セクション見出しを作成できます。';

  @override
  String get hintImportMethods => 'URL、写真、PDF、さらにはInstagramやTikTokからレシピをインポート！';

  @override
  String get hintMealPlanAutoFill => 'レシピを献立にドラッグするか、日をタップしてコレクションから選択。';

  @override
  String get hintRecipeScaling => 'レシピのサービング数をタップして、材料を増減させましょう。';

  @override
  String get hintShoppingListGen => 'ワンタップでレシピの材料を買い物リストに追加。';

  @override
  String get hintRecipeNotes => 'レシピに個人メモを追加：コツ、アレンジ、思い出など。';

  @override
  String get hintCookbookOrganization => '複数のレシピブックを作成して、テーマや場面ごとにレシピを整理。';

  @override
  String get hintTagSystem => 'レシピにタグ付けして簡単フィルタリング。「時短」「お気に入り」などのカスタムタグを作成できます。';

  @override
  String get allergyMyAllergies => '私のアレルギー';

  @override
  String get allergyDisabledTab => '無効';

  @override
  String get allergyNoDisabledTitle => '無効な警告なし';

  @override
  String get allergyNoDisabledSubtitle => 'レシピのアレルギー警告を無効にすると、復元できるようにここに表示されます。';

  @override
  String get allergyDisabledInfo => 'これらのレシピはアレルギー警告が無効になっています。タップして復元します。';

  @override
  String trashRestoredMessage(String title) {
    return '「$title」を復元しました';
  }

  @override
  String get nutrientCalories => 'カロリー';

  @override
  String get nutrientTotalFat => '総脂質';

  @override
  String get nutrientSaturatedFat => '飽和脂肪酸';

  @override
  String get nutrientTransFat => 'トランス脂肪';

  @override
  String get nutrientMonounsaturatedFat => '一価不飽和脂肪酸';

  @override
  String get nutrientPolyunsaturatedFat => '多価不飽和脂肪酸';

  @override
  String get nutrientCarbohydrates => '炭水化物';

  @override
  String get nutrientFiber => '食物繊維';

  @override
  String get nutrientSugars => '糖質';

  @override
  String get nutrientProtein => 'タンパク質';

  @override
  String get nutrientCholesterol => 'コレステロール';

  @override
  String get nutrientSodium => 'ナトリウム';

  @override
  String get nutrientPotassium => 'カリウム';

  @override
  String get nutrientCalcium => 'カルシウム';

  @override
  String get nutrientIron => '鉄';

  @override
  String get nutrientMagnesium => 'マグネシウム';

  @override
  String get nutrientPhosphorus => 'リン';

  @override
  String get nutrientZinc => '亜鉛';

  @override
  String get nutrientCopper => '銅';

  @override
  String get nutrientManganese => 'マンガン';

  @override
  String get nutrientSelenium => 'セレン';

  @override
  String get nutrientVitaminA => 'ビタミンA';

  @override
  String get nutrientVitaminC => 'ビタミンC';

  @override
  String get nutrientVitaminD => 'ビタミンD';

  @override
  String get nutrientVitaminE => 'ビタミンE';

  @override
  String get nutrientVitaminK => 'ビタミンK';

  @override
  String get nutrientThiaminB1 => 'チアミン (B1)';

  @override
  String get nutrientRiboflavinB2 => 'リボフラビン (B2)';

  @override
  String get nutrientNiacinB3 => 'ナイアシン (B3)';

  @override
  String get nutrientPantothenicAcidB5 => 'パントテン酸 (B5)';

  @override
  String get nutrientVitaminB6 => 'ビタミンB6';

  @override
  String get nutrientVitaminB12 => 'ビタミンB12';

  @override
  String get nutrientFolate => '葉酸';

  @override
  String get nutrientCholine => 'コリン';

  @override
  String get nutrientCategoryMacronutrients => '三大栄養素';

  @override
  String get nutrientCategoryMinerals => 'ミネラル';

  @override
  String get nutrientCategoryVitamins => 'ビタミン';

  @override
  String get nutrientCarbs => '炭水化物';

  @override
  String get nutrientFat => '脂質';

  @override
  String nutritionKcalPerServing(int count) {
    return '$count kcal/1食';
  }

  @override
  String nutritionKcalTotal(int count) {
    return '$count kcal 合計';
  }

  @override
  String get shareShoppingList => '買い物リストを共有';

  @override
  String get shareOneTimeLink => 'ワンタイムリンク';

  @override
  String get shareOneTimeLinkSubtitle => '無料 • 24時間有効 • 閲覧/ダウンロードのみ';

  @override
  String get shareGenerateLink => 'リンクを生成';

  @override
  String get shareFamilyShare => 'ファミリー共有';

  @override
  String get shareFamilySyncSubtitle => 'リアルタイム同期、メンバーごとの権限';

  @override
  String get shareFamilyCreateJoin => '共有するには家族を作成または参加してください';

  @override
  String get shareFamilyUpgradeMessage => 'Cloud Syncにアップグレードして、レシピブックやリストを家族とリアルタイムで共有しましょう。';

  @override
  String get shareFamilySignIn => 'ファミリー共有を利用するにはサインインしてください';

  @override
  String get shareFamilySetupInSettings => '設定 → ファミリー共有で家族を作成または参加';

  @override
  String get shareSharedWith => '共有先';

  @override
  String get shareRevoked => '共有を取り消しました';

  @override
  String get shareSignInRequired => '共有リンクを作成するにはサインインしてください';

  @override
  String get shareCreateFailed => 'リンクの作成に失敗しました';

  @override
  String get shareNoFamilyMembers => '共有できる家族メンバーがいません';

  @override
  String get shareAddFamilyMembers => '家族メンバーを追加';

  @override
  String get shareWith => '共有先';

  @override
  String shareSharedWithMember(String name) {
    return '$nameと共有中';
  }

  @override
  String get shareShareFailed => '共有に失敗しました';

  @override
  String get shareLinkCopied => 'リンクをコピーしました！';

  @override
  String shareLinkExpiresIn(int hours) {
    return '$hours時間後に期限切れ';
  }

  @override
  String get shareRevoke => '取り消し';

  @override
  String get shareUpgrade => 'アップグレード';

  @override
  String get sharePermReadOnly => '読み取り専用';

  @override
  String get sharePermAddOnly => '追加のみ';

  @override
  String get sharePermFullEdit => '完全編集';

  @override
  String get sharePermFullAccess => 'フルアクセス';

  @override
  String get sharePermViewRecipes => 'レシピの閲覧が可能';

  @override
  String get sharePermAddRecipes => '新しいレシピの追加が可能';

  @override
  String get sharePermEditRecipes => 'すべてのレシピの編集が可能';

  @override
  String get sharePermViewItems => 'アイテムの閲覧が可能';

  @override
  String get sharePermAddItems => 'アイテムの追加、自分のものの編集が可能';

  @override
  String get sharePermEditItems => 'アイテムの編集と削除が可能';

  @override
  String get shareUnknownMember => '不明';

  @override
  String get subscriptionTitle => 'サブスクリプション';

  @override
  String get subscriptionUpgradeToPro => 'Proにアップグレード';

  @override
  String get subscriptionUnlockFeatures => 'クラウド同期、スマートインポートなどを解除。';

  @override
  String get subscriptionViewPlans => 'プランを見る';

  @override
  String get subscriptionRestored => '購入の復元に成功しました！';

  @override
  String get subscriptionNoPurchases => '過去の購入が見つかりませんでした。';

  @override
  String subscriptionRestoreFailed(String error) {
    return '復元に失敗しました: $error';
  }

  @override
  String get subscriptionRestorePurchases => '購入を復元';

  @override
  String subscriptionCancelledUntil(String date) {
    return 'キャンセル済み：$dateまでアクセス可能';
  }

  @override
  String get subscriptionRenews => '更新日';

  @override
  String get subscriptionPlan => 'プラン';

  @override
  String get subscriptionLifetime => '永久：期限なし';

  @override
  String get subscriptionManage => 'サブスクリプション管理';

  @override
  String get subscriptionUnknownDate => '不明';

  @override
  String get subscriptionUpgradeToUnlock => 'Proにアップグレードして解除';

  @override
  String get subscriptionProBadge => 'PRO';

  @override
  String get customThemeTitle => 'カスタムテーマ';

  @override
  String get customThemeColors => '色';

  @override
  String get customThemeBackground => '背景';

  @override
  String get customThemeBackgroundDesc => 'アプリの背景、スキャフォールド';

  @override
  String get customThemePrimary => 'プライマリ';

  @override
  String get customThemePrimaryDesc => 'ボタン、ハイライト、アプリバー';

  @override
  String get customThemeAccent => 'アクセント';

  @override
  String get customThemeAccentDesc => 'FAB、スイッチ、セカンダリハイライト';

  @override
  String get customThemeStartFromPreset => 'プリセットから開始';

  @override
  String get customThemeLightMode => 'ライト';

  @override
  String get customThemeDarkMode => 'ダーク';

  @override
  String customThemeLinkedOverlay(String mode) {
    return '$modeテーマから自動生成されます';
  }

  @override
  String get customThemeUnlockButton => '色をカスタマイズ';

  @override
  String customThemeLinkButton(String mode) {
    return '$modeにリンク';
  }

  @override
  String get customThemeLivePreview => 'ライブプレビュー';

  @override
  String get settingsUserFallback => 'ユーザー';

  @override
  String get settingsManageSection => '管理';

  @override
  String get settingsExportNone => '未選択';

  @override
  String get settingsExportPartial => '部分バックアップ';

  @override
  String get settingsSystemLanguage => 'システム';

  @override
  String get tierFamily => 'ファミリー';

  @override
  String get tierCreator => 'クリエイター';

  @override
  String get tierFreeName => '無料';

  @override
  String get tierPremiumName => 'プレミアム';

  @override
  String get tierCloudSyncName => 'Cloud Sync';

  @override
  String get tierCloudSyncFamilyName => 'Cloud Sync ファミリー';

  @override
  String get tierCreatorName => 'クリエイター';

  @override
  String get nutritionEstimated => '推定値';

  @override
  String get nutritionTipMatch => '食材をタップしてUSDAの対応を変更';

  @override
  String get nutritionTipManual => '正確な栄養値がわかる場合は入力してください';

  @override
  String get nutritionTipSpecific => '具体的な種類を選択してください（例：「薄力粉」だけでなく「小麦粉」）';

  @override
  String get nutritionTipSaved => '修正内容は今後のレシピに保存されます';

  @override
  String get nutritionGotIt => '了解';

  @override
  String get nutritionScaleMultiplier => '倍率';

  @override
  String get nutritionScaleHelper => '1.0 = レシピ全量';

  @override
  String nutritionOpenRecipe(String title) {
    return '$titleを開く';
  }

  @override
  String get nutrientCal => 'カロリー';

  @override
  String get nutrientSugar => '糖質';

  @override
  String get appearanceCustomThemeRequiresPremium => 'カスタムテーマにはプレミアムが必要です';

  @override
  String get appearancePremiumBadge => 'プレミアム';

  @override
  String get substitutionsAll => 'すべて';

  @override
  String substitutionsCount(int count, String category) {
    return '$count件の代用品 • $category';
  }

  @override
  String get colorPickerTitle => '色を選択';

  @override
  String get colorPickerHex => 'Hex';

  @override
  String get colorPickerSelect => '選択';

  @override
  String get scanSelectPages => '複数ページを選択';

  @override
  String get scanNoTextPdf => 'PDFにテキストが見つかりませんでした。より鮮明なスキャンまたはテキスト貼り付けオプションをお試しください。';

  @override
  String scanLittleTextPdf(int count) {
    return 'PDFでテキストがほとんど検出されませんでした（$count文字）。スキャンがぼやけている可能性があります。より高品質なPDFで試すか、テキスト貼り付けオプションをお試しください。';
  }

  @override
  String get scanNoRecipePdf => 'PDFにレシピが見つかりませんでした。ページに材料か手順が載っているか確認するか、代わりにテキストを貼り付けてください。';

  @override
  String get scanNoTextImage => '画像にテキストが見つかりませんでした。より良い照明で撮影するか、テキスト貼り付けオプションをお試しください。';

  @override
  String scanLittleTextImage(int count) {
    return 'テキストがほとんど検出されませんでした（$count文字）。より鮮明な写真で撮り直すか、テキスト貼り付けオプションをお試しください。';
  }

  @override
  String get scanNoRecipeImage => '画像にレシピが見つかりませんでした。写真に材料か手順が写っているか確認するか、代わりにテキストを貼り付けてください。';

  @override
  String scanProgress(int current, int total) {
    return 'ページ$current/$totalをスキャン中...';
  }

  @override
  String get communityTagHint => 'カスタムタグを追加...';

  @override
  String get tagPickerOrganize => 'タグでレシピを整理できます';

  @override
  String get tagPickerLoadDefaults => 'デフォルトタグを読み込む';

  @override
  String get tagPickerExampleHint => '例: デートナイト';

  @override
  String drawerProTier(String tier) {
    return 'Pro、$tier';
  }

  @override
  String get accountStoreFallback => 'ストア';

  @override
  String get communityUnpublishDialogTitle => 'このクックブックの公開を取り消しますか？';

  @override
  String get communityUnpublishDialogMessage => 'コミュニティから削除されます。レシピは影響を受けません。';

  @override
  String get communityPublishAnotherCookbook => '+ 別のクックブックを公開';

  @override
  String get communityShareMoreWithCommunity => 'コミュニティとさらに共有';

  @override
  String get communityUploading => 'アップロード中...';

  @override
  String get communityStatRecipes => 'レシピ';

  @override
  String get communityStatDownloads => 'ダウンロード';

  @override
  String get communityStatRating => '評価';

  @override
  String get communityRemovedByModerator => 'このクックブックはモデレーターにより削除されました。';

  @override
  String get communityBrowseRecipes => 'レシピ';

  @override
  String get communityBrowseCookbooks => 'クックブック';

  @override
  String get communityNoRecipesYet => 'コミュニティレシピはまだありません';

  @override
  String get communityTryDifferentSearch => '別の検索語を試すか、フィルターをクリア';

  @override
  String get communityBeFirstToShare => 'コミュニティで最初のクックブックを共有しましょう！';

  @override
  String get communityPublishToShare => 'クックブックを公開してレシピを共有しましょう！';

  @override
  String communityFromCookbook(String name) {
    return '$nameより';
  }

  @override
  String communityIngredientsCount(int count) {
    return '$count材料';
  }

  @override
  String communitySaveRecipeTo(String title) {
    return '「$title」を保存先...';
  }

  @override
  String get communityNewCookbook => '新しいクックブック';

  @override
  String get communityExistingCookbook => '既存のクックブック';

  @override
  String get communityAddToExistingCookbook => '既存のクックブックに追加';

  @override
  String get communityChooseCookbook => 'クックブックを選択';

  @override
  String get communityNoCookbooksYetSaveNew => 'クックブックがまだありません。レシピは新しいクックブックに保存されます。';

  @override
  String get communityCreateCookbookFirstToSave => 'レシピを保存するには先にクックブックを作成';

  @override
  String get communitySaveTo => '保存先:';

  @override
  String communitySaveRecipeCount(int count) {
    return '$count件のレシピを保存';
  }

  @override
  String get communityFailedToSaveRating => '評価の保存に失敗しました。もう一度お試しください。';

  @override
  String get communityDownloadingCookbook => 'クックブックをダウンロード中...';

  @override
  String get communitySavingRecipes => 'レシピを保存中...';

  @override
  String communityPartialDownloadSuccess(int count, String title) {
    return '「$title」から$count件のレシピを保存しました';
  }

  @override
  String get communityCannotReportOwn => '自分の公開物は報告できません';

  @override
  String get communityEditCookbook => 'クックブックを編集';

  @override
  String get communityEditTitle => 'タイトル';

  @override
  String get communityEditDescriptionLabel => '説明';

  @override
  String get communityEditTagsLabel => 'タグ';

  @override
  String get communityCookbookUpdated => 'クックブックを更新しました';

  @override
  String get communityFailedToUpdate => '更新に失敗しました';

  @override
  String get communitySaveChanges => '変更を保存';

  @override
  String get communityEditTooltip => '編集';

  @override
  String get communitySelectAllRecipes => 'すべて選択';

  @override
  String get communityDeselectAllRecipes => 'すべて選択解除';

  @override
  String communitySelectedOfTotal(int selected, int total) {
    return '$selected/$totalを選択中';
  }

  @override
  String communityDownloadRecipes(int count) {
    return '$count件のレシピをダウンロード';
  }

  @override
  String get communityNotCurrentlyRated => '未評価';

  @override
  String get communityCannotRateOwnCookbook => '自分のクックブックは評価できません';

  @override
  String get communitySelectIndividualRecipes => '個別のレシピを選択';

  @override
  String communityWithImages(String size) {
    return '$size（画像付き）';
  }

  @override
  String get communitySaveRecipe => 'レシピを保存';

  @override
  String get communityNoCookbooksYetCreate => 'クックブックがありません';

  @override
  String get communityCreateCookbookFirst => '先にクックブックを作成してください';

  @override
  String get communitySavingRecipe => 'レシピを保存中...';

  @override
  String communityRecipeSaved(String title) {
    return '「$title」を保存しました！';
  }

  @override
  String communityFailedToSave(String error) {
    return '保存に失敗: $error';
  }

  @override
  String get communitySaveToMyCookbooks => 'マイクックブックに保存';

  @override
  String get communityViewCookbook => 'クックブックを表示';

  @override
  String get communityPublishInProgress => '公開中, まずアップロードをキャンセルしてください';

  @override
  String get communityUnknownError => '不明なエラー';

  @override
  String get communityUploadCancelled => 'アップロードがキャンセルされました';

  @override
  String get communityCancelUpload => 'アップロードをキャンセル';

  @override
  String get communityCancelling => 'キャンセル中...';

  @override
  String get communityPublishingFailed => '公開に失敗しました';

  @override
  String communityTagsSummary(int count) {
    return '$countタグ';
  }

  @override
  String get creatorNotFound => 'クリエイターが見つかりません';

  @override
  String creatorMemberSince(String date) {
    return '$dateから';
  }

  @override
  String get creatorStatRecipes => 'レシピ';

  @override
  String get creatorStatCookbooks => 'クックブック';

  @override
  String get creatorStatDownloads => 'ダウンロード';

  @override
  String get creatorStatAvgRating => '平均評価';

  @override
  String get creatorPublishedCookbooks => '公開クックブック';

  @override
  String get creatorNoCookbooksYet => '公開済みクックブックはまだありません';

  @override
  String creatorRecipesCount(int count) {
    return '$countレシピ';
  }

  @override
  String get follow => 'フォロー';

  @override
  String get following => 'フォロー中';

  @override
  String get unfollow => 'フォロー解除';

  @override
  String get followers => 'フォロワー';

  @override
  String get followingLabel => 'フォロー中';

  @override
  String get cannotFollowSelf => '自分自身をフォローできません';

  @override
  String get paywallUpgradeTitle => 'Recipe Spellbookをアップグレード';

  @override
  String get paywallSubtitle => 'すべてのデバイスであなたのレシピを。\nずっと。';

  @override
  String get paywallPremiumTitle => 'プレミアム';

  @override
  String get paywallFamilyTitle => 'ファミリー';

  @override
  String get paywallPremiumFeature1 => 'すべてのデバイスでクラウド同期';

  @override
  String get paywallPremiumFeature2 => 'ステップ写真';

  @override
  String get paywallPremiumFeature3 => '自動バックアップ';

  @override
  String get paywallFamilyFeature1 => 'プレミアムのすべて';

  @override
  String get paywallFamilyFeature2 => '最大30人の家族で同期';

  @override
  String get paywallFamilyFeature3 => '共有クックブック＆買い物リスト';

  @override
  String paywallGetPlan(String planName, String planPrice) {
    return '$planNameを取得：$planPrice';
  }

  @override
  String get paywallRestorePurchases => '購入を復元';

  @override
  String get paywallCompleteYourPurchase => '購入を完了';

  @override
  String get paywallCompleteMessage => '購入後、下の「更新」をタップして有効化してください。';

  @override
  String get paywallRefresh => '更新';

  @override
  String get paywallYoureAllSet => '準備完了！';

  @override
  String get paywallPurchaseNotDetected => '購入がまだ検出されていません。もう一度更新してください。';

  @override
  String get paywallWebComingSoon => 'Web購入は近日公開';

  @override
  String get paywallWebMessage => 'AndroidまたはiOSでアップグレードすれば、すべてのデバイスに同期されます。';

  @override
  String get paywallFreeLabel => '無料';

  @override
  String get paywallPremiumLabel => 'プレミアム';

  @override
  String get paywallFamilyLabel => 'ファミリー';

  @override
  String get paywallUnlimitedRecipes => 'レシピ無制限';

  @override
  String get paywallCloudSync => 'クラウド同期';

  @override
  String get paywallFamilySharing => 'ファミリー共有';

  @override
  String get adminModerationPanel => 'モデレーションパネル';

  @override
  String get adminPendingReview => 'レビュー待ち';

  @override
  String get adminPendingFlags => '保留中のフラグ';

  @override
  String get adminPendingReports => '保留中の報告';

  @override
  String get adminUserReports => 'ユーザー報告';

  @override
  String get adminAllClear => '問題なし！';

  @override
  String get adminNoPendingItems => 'レビュー待ちのアイテムはありません';

  @override
  String get adminFailedToApprove => '承認に失敗しました';

  @override
  String get adminFailedToRemove => '削除に失敗しました';

  @override
  String get adminFlagApproved => 'フラグを承認（公開を削除）';

  @override
  String get adminFailedToApproveFlag => 'フラグの承認に失敗しました';

  @override
  String get adminFlagRejected => 'フラグを拒否（公開を維持）';

  @override
  String get adminFailedToRejectFlag => 'フラグの拒否に失敗しました';

  @override
  String get adminContentRemovedResolved => 'コンテンツを削除し報告を解決しました';

  @override
  String get adminReportDismissed => '報告を却下しました';

  @override
  String get adminFailedToResolveReport => '報告の解決に失敗しました';

  @override
  String adminByPublisher(String name, int count) {
    return '$name、$countレシピ';
  }

  @override
  String get adminApprove => '承認';

  @override
  String get adminRemove => '削除';

  @override
  String adminReportedBy(String name) {
    return '報告者: $name';
  }

  @override
  String adminReason(String reason) {
    return '理由: $reason';
  }

  @override
  String get adminRemoveContent => 'コンテンツを削除';

  @override
  String get adminDismissReport => '報告を却下';

  @override
  String get adminDismissFlag => 'フラグを却下';

  @override
  String get accountProfileUpdated => 'プロフィールを更新しました';

  @override
  String get accountProfileUpdateFailed => 'プロフィールの更新に失敗しました';

  @override
  String get accountProfilePictureUpdated => 'プロフィール写真を更新しました';

  @override
  String get accountProfilePictureUpdateFailed => 'プロフィール写真の更新に失敗しました';

  @override
  String get accountFailedToUploadImage => '画像のアップロードに失敗しました';

  @override
  String get accountDisplayNameHint => '表示名';

  @override
  String get menuDrawerYourStuff => 'あなたのもの';

  @override
  String get menuDrawerOrganize => 'レシピコレクションを整理';

  @override
  String get menuDrawerImportSubtitle => 'URL、写真、ファイルから';

  @override
  String get menuDrawerTransferSubtitle => 'デバイス間でレシピを移動';

  @override
  String get menuDrawerApp => 'アプリ';

  @override
  String get menuDrawerSettingsSubtitle => 'テーマ、言語、環境設定';

  @override
  String get moreAddRecipes => 'レシピを追加';

  @override
  String get moreSharing => '共有とファミリー';

  @override
  String get moreScanProduct => '商品のバーコードをスキャン';

  @override
  String get moreScanProductSubtitle => 'パッケージ商品を検索';

  @override
  String menuDrawerCouldNotOpenUrl(String url) {
    return '$urlを開けませんでした';
  }

  @override
  String menuDrawerCouldNotOpenLink(String error) {
    return 'リンクを開けませんでした: $error';
  }

  @override
  String get menuDrawerCouldNotOpenEmail => 'メールクライアントを開けませんでした';

  @override
  String menuDrawerCouldNotOpenEmailError(String error) {
    return 'メールを開けませんでした: $error';
  }

  @override
  String get menuDrawerGuest => 'ゲスト';

  @override
  String get menuDrawerCommunity => 'コミュニティ';

  @override
  String get menuDrawerPublishToBuildStats => 'クックブックを公開して統計を始めましょう';

  @override
  String get menuDrawerRecipesUploaded => 'レシピ\nアップロード済み';

  @override
  String get menuDrawerDownloads => 'ダウンロード';

  @override
  String get menuDrawerRating => '評価';

  @override
  String get recipeListCopyToCookbook => 'クックブックにコピー';

  @override
  String get recipeListMoveToCookbook => 'クックブックに移動';

  @override
  String recipeListCopyingRecipes(int count) {
    return '$count件のレシピをコピー中...';
  }

  @override
  String recipeListMovingRecipes(int count) {
    return '$count件のレシピを移動中...';
  }

  @override
  String get recipeListCreateAnotherFirst => '先に別のクックブックを作成してください';

  @override
  String get recipeListSortNewest => '新しい順';

  @override
  String get recipeListSortOldest => '古い順';

  @override
  String get recipeListSortRating => '評価順';

  @override
  String get recipeListSortQuickest => '時間順';

  @override
  String get recipeListSizeSmall => '小';

  @override
  String get recipeListSizeMedium => '中';

  @override
  String get recipeListSizeLarge => '大';

  @override
  String get recipeListPinned => 'ピン留め';

  @override
  String get recipeListDeselectAll => 'すべて選択解除';

  @override
  String get recipeListSelectAll => 'すべて選択';

  @override
  String get plannerPreviousWeek => '前の週';

  @override
  String get plannerNextWeek => '次の週';

  @override
  String get plannerMoreOptions => 'その他のオプション';

  @override
  String get homeScreenSwitchCookbook => 'クックブックを切替';

  @override
  String get homeScreenNewCookbook => '新しいクックブック';

  @override
  String get shareViewerSharedRecipe => '共有レシピ';

  @override
  String get shareViewerGoHome => 'ホームへ';

  @override
  String shareViewerSharedBy(String name) {
    return '$nameが共有';
  }

  @override
  String shareViewerExpires(String date) {
    return '有効期限: $date';
  }

  @override
  String get importIssues => 'インポートの問題';

  @override
  String trashPermanentlyDeleteConfirm(int count) {
    return '$count件のレシピを完全に削除しますか？取り消せません。';
  }

  @override
  String trashDeletingRecipes(int count) {
    return '$count件のレシピを削除中...';
  }

  @override
  String get trashDeletingAllRecipes => 'レシピを削除中...';

  @override
  String cookbooksError(String error) {
    return 'エラー: $error';
  }

  @override
  String get cookbooksShareFromApp => 'Recipe Spellbookから共有';

  @override
  String get cookbooksPublishFailed => '公開に失敗しました';

  @override
  String get displayName => '表示名';

  @override
  String get editDisplayName => '表示名を編集';

  @override
  String get displayNameHelper => 'プロフィールやコミュニティで使用されます。';

  @override
  String get saveName => '名前を保存';

  @override
  String get nameContainsUnsupported => '名前に使用できない文字が含まれています';

  @override
  String get nameTooShort => '名前は2文字以上必要です';

  @override
  String get communitySection => 'コミュニティ';

  @override
  String get subscriptionSection => 'サブスクリプション';

  @override
  String get integrationsSection => '連携';

  @override
  String get dangerZoneSection => '危険ゾーン';

  @override
  String get unlockPremium => 'プレミアムを解除';

  @override
  String get oneTimePurchaseDesc => '一回払い、永久にあなたのもの、サブスクなし';

  @override
  String get viewPlansPrice => 'プランを見る：\$6.99';

  @override
  String get premiumActive => 'プレミアム：有効';

  @override
  String get familyActive => 'ファミリー：有効';

  @override
  String get cloudSyncEnabled => 'クラウド同期が有効';

  @override
  String get sharedWithMembers => '最大30人と共有';

  @override
  String get yourForever => '永久にあなたのもの';

  @override
  String get publishCookbookToStart => 'クックブックを公開して統計を始めましょう';

  @override
  String get removePhoto => '写真を削除';

  @override
  String get chooseFromLibrary => 'ライブラリから選択';

  @override
  String get deleteAccountTitle => 'アカウントを完全に削除しますか？';

  @override
  String get deleteAccountWarning => '削除される内容:\n· 保存されたすべてのレシピ\n· すべてのクックブック\n· コミュニティへの公開物\n· すべてのアカウントデータ\n\nこの操作は取り消せません。';

  @override
  String get typeDeleteToConfirmAccount => '確認のため削除と入力:';

  @override
  String get deleteForever => '完全に削除';

  @override
  String nameCooldownMessage(String date) {
    return '$dateに名前を再変更できます';
  }

  @override
  String get reportAccount => 'このアカウントを報告';

  @override
  String get reportAccountTitle => 'このアカウントを報告する理由は？';

  @override
  String get reportSpam => 'スパムまたは偽アカウント';

  @override
  String get reportInappropriate => '不適切なコンテンツ';

  @override
  String get reportStolen => 'レシピの盗用 / 著作権侵害';

  @override
  String get reportHarassment => '嫌がらせ';

  @override
  String get reportOther => 'その他';

  @override
  String get submitReport => '報告を送信';

  @override
  String get reportSubmitted => '報告ありがとうございます。まもなくレビューします。';

  @override
  String get alreadyReportedRecently => '最近このアカウントを報告済みです';

  @override
  String get cannotReportSelf => '自分自身を報告できません';

  @override
  String get pendingAccountReports => 'アカウント報告';

  @override
  String get accountReportsResolved => 'アカウント報告を解決しました';

  @override
  String get accountReportDismissed => 'アカウント報告を却下しました';

  @override
  String get communityTrending => 'トレンド';

  @override
  String get communitySearchTags => 'タグを検索...';

  @override
  String communityNoTagsFound(String query) {
    return '「$query」に一致するタグがありません';
  }

  @override
  String get communityConfirm => '確認';

  @override
  String get cravingCardTitle => '何が食べたい？';

  @override
  String get cravingCardSubtitle => '気分に合ったレシピを見つけよう';

  @override
  String get cravingStep1Title => '今の気分は？';

  @override
  String get cravingStep2Title => 'もっと具体的に？';

  @override
  String get cravingStep3Title => 'どこから探す？';

  @override
  String get cravingResultsTitle => '見つかったレシピ';

  @override
  String get cravingPickOneOrMore => '1つ以上選んでください';

  @override
  String get cravingMoodHint => 'きっと気に入るレシピが見つかります';

  @override
  String cravingCountSelected(int count) {
    return '$count件選択中';
  }

  @override
  String get cravingCategoryHint => '任意。何でもOKならスキップ';

  @override
  String get cravingCategoryNarrowHint => '絞り込むかスキップ';

  @override
  String get cravingMoodSweet => '甘い';

  @override
  String get cravingMoodSavory => '塩味';

  @override
  String get cravingMoodLight => '軽い';

  @override
  String get cravingMoodFilling => '満足感';

  @override
  String get cravingMoodQuick => '時短';

  @override
  String get cravingMoodSpecial => '特別な何か';

  @override
  String get cravingCatDessert => 'デザート';

  @override
  String get cravingCatPastry => 'ペストリー';

  @override
  String get cravingCatBakedGoods => '焼き菓子';

  @override
  String get cravingCatBreakfast => '朝食';

  @override
  String get cravingCatDinner => '夕食';

  @override
  String get cravingCatLunch => '昼食';

  @override
  String get cravingCatAppetizer => '前菜';

  @override
  String get cravingCatSoup => 'スープ';

  @override
  String get cravingCatSauce => 'ソース';

  @override
  String get cravingCatSalad => 'サラダ';

  @override
  String get cravingCatSnack => 'スナック';

  @override
  String get cravingCatMainDish => 'メインディッシュ';

  @override
  String get cravingCatPasta => 'パスタ';

  @override
  String get cravingCatRice => 'ご飯もの';

  @override
  String get cravingCatCasserole => 'キャセロール';

  @override
  String get cravingCatUnder20 => '20分以内';

  @override
  String get cravingCatUnder30 => '30分以内';

  @override
  String get cravingCat5Ings => '材料5つ以下';

  @override
  String get cravingCatImpressive => '本格的';

  @override
  String get cravingCatCrowdPleaser => 'みんなに人気';

  @override
  String get cravingCatFavorites => 'お気に入り';

  @override
  String get cravingSourceMyRecipesTitle => '保存済みレシピ';

  @override
  String get cravingSourceMyRecipesSubtitle => 'あなたのライブラリから';

  @override
  String get cravingSourceCommunityTitle => '新しい発見';

  @override
  String get cravingSourceCommunitySubtitle => 'コミュニティから';

  @override
  String get cravingSourceBothTitle => '両方：おまかせ';

  @override
  String get cravingSourceBothSubtitle => 'あなたのとコミュニティのミックス';

  @override
  String get cravingReshuffle => 'シャッフル';

  @override
  String cravingFoundRecipes(int count) {
    return '$count件のレシピが見つかりました';
  }

  @override
  String get cravingNothingFound => 'このフィルターでは見つかりませんでした';

  @override
  String get cravingTryBroader => '条件を広げるかシャッフルしてみましょう';

  @override
  String get cravingAdjustFilters => 'フィルターを調整';

  @override
  String get cravingCookThis => 'このレシピを作る';

  @override
  String get cravingViewRecipe => 'レシピを見る';

  @override
  String get cravingNext => '次へ';

  @override
  String get cravingBack => '戻る';

  @override
  String get cravingSkipStep => 'スキップ →';

  @override
  String get cravingFindRecipes => 'レシピを探す';

  @override
  String get mergeCookbooksMenu => 'クックブックを統合';

  @override
  String get mergeCookbooksTitle => 'クックブックを統合';

  @override
  String get mergeCookbooksNameLabel => '新しいクックブック名';

  @override
  String get mergeCookbooksDefaultName => '統合クックブック';

  @override
  String get mergeCookbooksNeedTwo => '統合には2つ以上のクックブックが必要です';

  @override
  String get mergeCookbooksNoRecipes => '統合するレシピがありません';

  @override
  String mergeCookbooksMerging(int count) {
    return '$count件のレシピを統合中...';
  }

  @override
  String mergeCookbooksCreated(String name, int count) {
    return '「$name」を作成しました（$countレシピ）';
  }

  @override
  String mergeCookbooksFailed(String error) {
    return '統合に失敗: $error';
  }

  @override
  String mergeCookbooksButton(int count) {
    return '$count冊のクックブックを統合';
  }

  @override
  String get mergeCookbooksCancel => 'キャンセル';

  @override
  String get combinedIngredients => '合計材料';

  @override
  String get communitySubRecipe => 'サブレシピ';

  @override
  String get copyToCookbook => 'クックブックにコピー';

  @override
  String get moveToCookbook => 'クックブックに移動';

  @override
  String get hintCookbookSwitcher => '上部のクックブック名をタップして切り替えましょう！';

  @override
  String get paywallPlanPremium => 'プレミアム';

  @override
  String get paywallPricePremium => '\$6.99';

  @override
  String get paywallSublinePremium => '一回払い、ずっとあなたのもの';

  @override
  String get paywallFeatureCloudSync => 'デバイス間クラウド同期';

  @override
  String get paywallFeatureStepPhotos => 'ステップ写真';

  @override
  String get paywallFeatureAutoBackups => '自動バックアップ';

  @override
  String get paywallPlanFamily => 'ファミリー';

  @override
  String get paywallSublineFamily => '一回払い、30人でシェア';

  @override
  String get paywallFeatureEverythingPremium => 'プレミアムのすべて';

  @override
  String get paywallFeatureFamilySync => '最大30人の家族で同期';

  @override
  String get paywallFeatureSharedCookbooks => '共有クックブック＆買い物リスト';

  @override
  String get paywallPriceAnchor => '他のレシピアプリは月5〜10ドル。これはそうじゃない。';

  @override
  String get paywallTrustLine => '一度の支払いで、永久にあなたのもの。';

  @override
  String get paywallPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get paywallTerms => '利用規約';

  @override
  String get paywallPurchaseSuccess => '購入完了！';

  @override
  String get paywallCheckoutOpened => 'ブラウザで購入を完了してください。';

  @override
  String get paywallWebComingSoonDesc => 'Web版のアプリ内購入は近日公開予定です。モバイルアプリからサブスクしてください。';

  @override
  String get paywallCompareFree => '無料';

  @override
  String get paywallCompareUnlimitedRecipes => 'レシピ無制限';

  @override
  String get paywallCompareCloudSync => 'クラウド同期';

  @override
  String get paywallCompareFamilySharing => 'ファミリー共有';

  @override
  String linkCurrentlyLinked(int count) {
    return '$count件リンク中';
  }

  @override
  String get linkSearchRecipes => 'レシピを検索...';

  @override
  String linkAvailable(int count) {
    return '$count件利用可能';
  }

  @override
  String linkNoMatch(String query) {
    return '「$query」に一致するものがありません';
  }

  @override
  String get linkNoRecipesAvailable => '利用可能なレシピがありません';

  @override
  String linkFoundInOtherCookbooks(int count) {
    return '他のクックブックに$count件あります';
  }

  @override
  String get linkCopyToCookbookNote => '他のクックブックのレシピはリンク時にコピーされます。';

  @override
  String get linkWillBeCopied => 'このクックブックにコピーされます';

  @override
  String get bulkCopyLabel => 'コピー';

  @override
  String get bulkDeleteLabel => '削除';

  @override
  String get bulkMoveLabel => '移動';

  @override
  String get bulkPinned => 'ピン留め';

  @override
  String get recipeListCreateCookbookFirst => '先に別のクックブックを作成してください';

  @override
  String recipeListRecipesCopied(int count) {
    return '$count件のレシピをコピーしました';
  }

  @override
  String recipeListRecipesMoved(int count) {
    return '$count件のレシピを移動しました';
  }

  @override
  String selectAllBar(int selectedCount, int totalCount) {
    return '$totalCount件中$selectedCount件選択中';
  }

  @override
  String get sortAToZ => 'A → Z';

  @override
  String get sortZToA => 'Z → A';

  @override
  String get sortNewest => '新しい順';

  @override
  String get sortOldest => '古い順';

  @override
  String get sortRating => '評価順';

  @override
  String get sortQuickest => '時間順';

  @override
  String get sortFavorites => 'お気に入り';

  @override
  String get viewSizeSmall => '小';

  @override
  String get viewSizeMedium => '中';

  @override
  String get viewSizeLarge => '大';

  @override
  String trashSelectedCount(int count) {
    return '$count件選択中';
  }

  @override
  String trashBulkRestored(int count) {
    return '$count件のレシピを復元しました';
  }

  @override
  String trashBulkDeleteConfirm(int count) {
    return '$count件のレシピを完全に削除しますか？取り消せません。';
  }

  @override
  String trashDeletingCount(int count) {
    return '$count件のレシピを削除中...';
  }

  @override
  String trashBulkDeleted(int count) {
    return '$count件のレシピを削除しました';
  }

  @override
  String get shareViewerExpired => 'この共有リンクは期限切れです';

  @override
  String get shareViewerExpiredLabel => '期限切れ';

  @override
  String get shareViewerFailed => '共有レシピの読み込みに失敗しました';

  @override
  String get shareViewerNoConnection => 'インターネット接続がありません';

  @override
  String shareViewerHoursRemaining(int hours) {
    return '残り$hours時間';
  }

  @override
  String shareViewerMinutesRemaining(int minutes) {
    return '残り$minutes分';
  }

  @override
  String shareViewerRecipeCount(int count) {
    return '$countレシピ';
  }

  @override
  String get shareViewerUntitled => '無題のレシピ';

  @override
  String get subRecipeSheetCopyTitle => 'サブレシピも一緒にコピーしますか？';

  @override
  String get subRecipeSheetMoveTitle => 'サブレシピも一緒に移動しますか？';

  @override
  String get subRecipeSheetDeleteTitle => 'レシピとサブレシピを削除しますか？';

  @override
  String get subRecipeSheetPublishTitle => 'サブレシピも一緒に公開しますか？';

  @override
  String get subRecipeSheetDownloadTitle => 'サブレシピも一緒にダウンロードしますか？';

  @override
  String subRecipeSheetSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このレシピは$count件のサブレシピにリンクしています',
    );
    return '$_temp0。含めたくないものはチェックを外してください。';
  }

  @override
  String subRecipeUsedInOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '他の$count件のレシピで使用中',
      one: '他の1件のレシピで使用中',
    );
    return '$_temp0';
  }

  @override
  String get subRecipeUsedNowhere => '他のレシピでは使用されていません';

  @override
  String autoLinkedSubRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のサブレシピを自動リンクしました',
      one: '1件のサブレシピを自動リンクしました',
    );
    return '$_temp0';
  }

  @override
  String get importNearDuplicateExisting => '類似あり';

  @override
  String get importNearDuplicateInternal => 'バッチ内に類似';

  @override
  String get backupReminderTitle => 'クラウド同期がオフです';

  @override
  String backupReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '前回のバックアップは$count日前です',
      one: '前回のバックアップは1日前です',
    );
    return '$_temp0';
  }

  @override
  String get backupReminderNever => 'サインインしてレシピを同期するか、手動でバックアップしてください。';

  @override
  String get backupReminderAction => 'サインイン';

  @override
  String get backupReminderSnooze => '後で通知';

  @override
  String get communityDownloadIncludeSubRecipesTitle => 'リンクされたサブレシピを含めますか？';

  @override
  String communityDownloadIncludeSubRecipesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '選択したレシピは$count件のサブレシピを参照しています。リンクが切れないように含めますか？',
      one: '選択したレシピは1件のサブレシピを参照しています。リンクが切れないように含めますか？',
    );
    return '$_temp0';
  }

  @override
  String get communityDownloadIncludeSubRecipes => 'サブレシピを含める';

  @override
  String get communityDownloadSkipSubRecipes => '含めない';

  @override
  String get actionMove => '移動';

  @override
  String get communityDownload => 'ダウンロード';

  @override
  String get exportFullZip => 'フルバックアップ (ZIP)';

  @override
  String get exportFullZipSubtitle => 'すべてのデータ+画像をまとめたアーカイブ';

  @override
  String get importFromFileSubtitle => '.jsonと.zipバックアップに対応';

  @override
  String get importErrorNoPicker => 'ファイル選択画面を開けませんでした。もう一度お試しください。';

  @override
  String get importErrorUnreadable => 'このバックアップファイルを読み取れませんでした。破損しているか、不完全な可能性があります。';

  @override
  String get importErrorNotABackup => 'このファイルはRecipe Spellbookのバックアップではありません。';

  @override
  String get importErrorMissingData => 'このzipファイルはRecipe Spellbookのバックアップではありません。data.jsonが含まれていません。';

  @override
  String get importErrorRestoreFailed => 'このバックアップを復元できませんでした。何もインポートされていません。';

  @override
  String get exportAdvanced => '詳細オプション';

  @override
  String get exportCurrentCookbookSubtitle => '現在のクックブックのJSONファイル';

  @override
  String get exportJsonCustom => 'カスタムJSONエクスポート';

  @override
  String get editAsText => 'テキストで編集';

  @override
  String get editAsList => 'リストで編集';

  @override
  String get stepsBulkEditHint => '各手順は空行で区切ってください';

  @override
  String get stepsBulkEditImagesWarning => '手順の数を変更すると、一部の手順写真が失われる場合があります。';

  @override
  String get publishToCommunity => 'コミュニティに公開';

  @override
  String get publishSingleRecipeTitle => 'レシピを公開';

  @override
  String get publishSingleRecipeBody => 'このレシピをコミュニティフィードに共有します。更新は同期されないため、変更を反映するには再公開してください。';

  @override
  String get publishSingleRecipeAction => '公開';

  @override
  String get publishSingleRecipeSuccess => '公開しました！';

  @override
  String get creatorsYouFollow => 'フォロー中のクリエイター';

  @override
  String get noCreatorsYouFollow => 'クリエイターをフォローすると、最新の公開がここに表示されます。';

  @override
  String get shoppingAlsoAddToMealPlan => '献立にも追加';

  @override
  String shoppingMealPlanAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを献立に追加しました',
      one: '1件のレシピを献立に追加しました',
    );
    return '$_temp0';
  }

  @override
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount件のレシピ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredientCount,
      locale: localeName,
      other: '$ingredientCount種の材料を選択中',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String shoppingItemsFromRecipes(int itemCount, int recipeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount件のレシピ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount個のアイテム',
    );
    return '$_temp0から$_temp1';
  }

  @override
  String shoppingAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個のアイテムをリストに追加',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAddingToList => '追加中…';

  @override
  String get shoppingMarkBought => '購入済みにする';

  @override
  String get shoppingDeleteChecked => 'チェック済みを削除';

  @override
  String get shareLinkEditDesc => 'リンクを知っている人は誰でも参加して、このリストを編集できます';

  @override
  String get shareLinkCheckDesc => 'リンクを知っている人は誰でも参加して、アイテムにチェックを付けられます';

  @override
  String get shareLinkViewDesc => 'リンクを知っている人は誰でもこのリストを閲覧できます';

  @override
  String get communityICookedThis => '作ってみた';

  @override
  String get communityICookedThisActive => '作りました';

  @override
  String get communitySignInToMarkCooked => '作ったレシピに印を付けて回数に加えるには、サインインしてください。';

  @override
  String get communityRepublishRecipes => '公開バージョンを更新';

  @override
  String get communityRepublishRecipesBody => '公開済みのレシピ内容を現在のバージョンに置き換えます。評価とダウンロード数は保持されます。';

  @override
  String get communityRepublishRecipesAction => '更新';

  @override
  String get communityRepublishSuccess => '公開バージョンを更新しました';

  @override
  String get shoppingItemRemoved => 'アイテムを削除しました';

  @override
  String shoppingItemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムを削除しました',
      one: '1件のアイテムを削除しました',
    );
    return '$_temp0';
  }

  @override
  String get publicationUnpublished => '公開を取り消しました';

  @override
  String get cookModeVoiceTitle => '音声操作';

  @override
  String get cookModeVoiceListening => '聞き取り中… 「next」「back」「pause」「set timer」と話してください';

  @override
  String get cookModeVoiceUnavailable => 'このデバイスでは音声操作を利用できません';

  @override
  String get communityRepublishSourceMissing => 'このデバイスで元のレシピが見つかりませんでした。更新版を共有するには、レシピから再度公開してください。';

  @override
  String get importNothingSaved => 'インポートに失敗しました。何も保存されていません。もう一度お試しください。';

  @override
  String get unsavedChangesBody => '保存していない変更があります。保存せずに移動しますか？';

  @override
  String get unsavedKeepEditing => '編集を続ける';

  @override
  String get unsavedDiscard => '破棄';

  @override
  String get ingredientMakeHeader => 'セクション見出しにする';

  @override
  String get ingredientMakeIngredient => '材料にする';

  @override
  String get shoppingMoveToList => 'リストに移動';

  @override
  String get shoppingNoOtherLists => '移動先のリストがありません';

  @override
  String shoppingMovedToList(String name) {
    return '$nameに移動しました';
  }

  @override
  String get exportSaveToDevice => 'デバイスに保存';

  @override
  String get exportSaveToDeviceSubtitle => 'バックアップのzipをファイルまたはダウンロードに保存します';

  @override
  String get exportShareZip => 'バックアップを共有';

  @override
  String get exportShareZipSubtitle => 'バックアップを別のアプリやデバイスに送信します';

  @override
  String get exportSaved => 'バックアップを保存しました';

  @override
  String get exportZipIncludeShopping => '買い物リストを含める';

  @override
  String get exportZipIncludeShoppingSubtitle => '完全バックアップに買い物リストを追加します';

  @override
  String get communityPublishCookbookOption => 'クックブックを公開';

  @override
  String get communityPublishCookbookOptionSub => 'クックブック全体を共有（5レシピ以上）';

  @override
  String get communityPublishSingleRecipeOption => '単一のレシピを公開';

  @override
  String get communityPublishSingleRecipeOptionSub => 'レシピを1件共有, クックブックは不要';

  @override
  String get communityPickRecipeToPublish => '公開するレシピを選択';

  @override
  String get communitySearchYourRecipes => '自分のレシピを検索…';

  @override
  String get chartCompactDonut => 'コンパクト';

  @override
  String get nutritionPaletteTitle => 'カラーパレット';

  @override
  String get paletteClassic => 'クラシック';

  @override
  String get paletteWarm => 'ウォーム';

  @override
  String get paletteCool => 'クール';

  @override
  String get paletteMono => 'モノ';

  @override
  String get plannerMonth => '月';

  @override
  String get plannerWeek => '週';

  @override
  String get plannerDay => '日';

  @override
  String get addItem => 'アイテムを追加';

  @override
  String get quickAddHint => 'アイテムを追加…';

  @override
  String get recentlyAdded => '追加しました';

  @override
  String get recipeEditIngredientsSteps => '材料と手順';

  @override
  String get plannerPrevMonth => '前の月';

  @override
  String get plannerNextMonth => '次の月';

  @override
  String get plannerPrevDay => '前の日';

  @override
  String get plannerNextDay => '次の日';

  @override
  String get joinLinkMenuLabel => '招待リンクで参加';

  @override
  String get joinLinkMenuSubtitle => '共有リスト、レシピ本、ファミリー';

  @override
  String get joinLinkTitle => '招待リンクで参加';

  @override
  String get joinLinkTitleList => '共有リストに参加';

  @override
  String get joinLinkTitleCookbook => '共有レシピ本に参加';

  @override
  String get joinLinkTitleFamily => 'ファミリーに参加';

  @override
  String get joinLinkListSubtitle => '受け取った招待リンクを貼り付け';

  @override
  String get joinLinkBody => '受け取った招待リンクまたはコードを貼り付けてください。共有の買い物リスト、レシピ本、ファミリーの招待に使えます。';

  @override
  String get joinLinkHint => '招待リンクまたはコードを貼り付け';

  @override
  String get joinLinkFromClipboard => 'クリップボードから入力しました';

  @override
  String get joinLinkInvalid => '招待リンクまたはコードではないようです';

  @override
  String get joinLinkOffline => 'コードを確認できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get inviteTryAnother => '別のリンクを試す';

  @override
  String get inviteErrorNetwork => '接続されていません。インターネット接続を確認して、もう一度お試しください。';

  @override
  String get inviteErrorSessionExpired => 'セッションの有効期限が切れました。続けるには、もう一度サインインしてください。';

  @override
  String get shareViewerTitleList => '共有の買い物リスト';

  @override
  String get shareViewerTitleCookbook => '共有レシピ本';

  @override
  String get shareViewerTitleLink => '共有リンク';

  @override
  String get shareViewerLoadFailed => 'このリンクを読み込めませんでした';

  @override
  String get shareViewerExpiredHint => '共有した人に新しいリンクを頼むか、別のリンクを貼り付けてください。';

  @override
  String get shareViewerJoinList => 'このリストに参加';

  @override
  String get shareViewerAddToLists => 'マイリストに追加';

  @override
  String shareViewerJoinCookbook(String name) {
    return '「$name」に参加';
  }

  @override
  String get shareViewerSignInToJoinList => 'この買い物リストに参加するにはサインインしてください。サインインするとすぐに追加されます。';

  @override
  String get shareViewerSignInToJoinCookbook => 'このレシピ本を共同編集するにはサインインしてください。サインインするとすぐに追加されます。';

  @override
  String get shareViewerJoinedList => '参加しました！買い物タブにあります。';

  @override
  String get shareViewerJoinedCookbook => '参加しました！レシピ本に追加されています。';

  @override
  String get shareViewerOwnItem => 'これはあなたのものです。すでにお持ちです。';

  @override
  String get shareViewerJoinNeedsSubscription => 'レシピ本の共同編集にはサブスクリプションが必要です。';

  @override
  String get shareViewerOwnerLapsed => 'オーナーのサブスクリプションが有効ではないため、現在このレシピ本は共有できません。';

  @override
  String get shareViewerNotCollab => 'このリンクは1回限りのコピー用で、共同編集への招待ではありません。';

  @override
  String get shareViewerJoinFailed => '参加できませんでした。もう一度お試しください。';

  @override
  String get familyJoinWithCodeOrLink => 'コードまたはリンクで参加';

  @override
  String get familySignInToUse => 'ファミリーを作成または参加するにはサインインしてください。';

  @override
  String get familyInviteMember => '家族を招待';

  @override
  String familyInviteSheetTitle(String familyName) {
    return '$familyNameに招待';
  }

  @override
  String get familyInviteSheetBody => '相手のスマートフォンのカメラでこのQRコードをスキャンしてもらうか、リンクを送ってください。「ファミリー → コードまたはリンクで参加」にリンクやコードを貼り付けることもできます。';

  @override
  String get familyInviteCode => '招待コード';

  @override
  String get familyInviteLink => '招待リンク';

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '残り$count枠',
    );
    return '$_temp0';
  }

  @override
  String get familyFullTitle => 'ファミリーの枠がいっぱいです';

  @override
  String familyFullOwnerBody(int max) {
    return '$max枠すべてが埋まっています。新しく招待するには、メンバーを削除するかプランをアップグレードしてください。';
  }

  @override
  String familyFullMemberBody(int max) {
    return '$max枠すべてが埋まっています。ファミリーのオーナーに空きを作ってもらってください。';
  }

  @override
  String get familyAloneHint => 'まだ誰も参加していません。誰かを招待して共有を始めましょう。';

  @override
  String get familyYou => 'あなた';

  @override
  String get familyPantrySwitch => 'パントリーを家族と共有';

  @override
  String get familyPantryHint => 'オンにした人は全員ひとつのパントリーを使います。誰かが追加したり使い切ったりすると、ほかの人にも表示されます。';

  @override
  String familyPantrySharedBy(String names) {
    return 'パントリーを共有中: $names';
  }

  @override
  String get familyPantryNobody => 'まだ誰もパントリーを共有していません。';

  @override
  String get familyPantryOn => 'あなたのパントリーは家族のパントリーになりました。';

  @override
  String get familyPantryOff => 'パントリーは自分専用に戻りました。家族のパントリーにあった食材のコピーも残っています。';

  @override
  String get familyPantryFailed => 'パントリーの共有を変更できませんでした。もう一度お試しください。';

  @override
  String get pantryFamilyShared => 'これは家族のパントリーです。ここでの変更は共有している全員に表示されます。';

  @override
  String get familyErrorSubscription => 'ファミリーを作成するにはプレミアムプランが必要です。';

  @override
  String get familyErrorFull => 'このファミリーは満員です。';

  @override
  String get familyErrorAlreadyInFamily => 'すでにファミリーに参加しています。別のファミリーに参加するには、先に脱退してください。';

  @override
  String get familyErrorInvalidCode => 'この招待コードは無効です。コードを確認するか、新しいリンクを頼んでください。';

  @override
  String get familyJoinScreenTitle => 'ファミリーへの招待';

  @override
  String familyJoinPrompt(String familyName) {
    return '$familyNameに参加しますか？';
  }

  @override
  String familyJoinInvitedBy(String name) {
    return '$nameさんから、レシピ本、買い物リスト、食事プランの共有に招待されました。';
  }

  @override
  String familyJoinGenericPrompt(String code) {
    return '招待コード$codeのファミリーに参加しますか？';
  }

  @override
  String get familyJoinSignIn => 'このファミリーに参加するにはサインインしてください。サインインするとすぐに参加できます。';

  @override
  String get familyJoinConfirm => 'ファミリーに参加';

  @override
  String familyJoinAlreadyMember(String familyName) {
    return 'すでに$familyNameに参加しています。';
  }

  @override
  String familyJoinInOtherFamily(String familyName) {
    return 'すでに$familyNameに参加しています。このファミリーに参加するには、先にそのファミリーを脱退してください。';
  }

  @override
  String familyJoinFullBody(String familyName, int max) {
    return '$familyNameは満員です（$max人中$max人）。オーナーにメンバーを削除するか、プランをアップグレードしてもらってください。';
  }

  @override
  String get familyJoinOpenFamily => 'ファミリーを開く';

  @override
  String get familyJoinInvalid => 'このファミリーへの招待は無効になっています';

  @override
  String get familyJoinInvalidHint => '招待コードが変更された可能性があります。新しいリンクを頼むか、別のリンクを貼り付けてください。';

  @override
  String get importLinksNotSaved => 'レシピ間のリンクを保存できませんでした';

  @override
  String importStoppedSomeFailed(int imported, int total, int failed) {
    return '$total件中$imported件のレシピをインポート、$failed件が失敗';
  }

  @override
  String get importDuplicateCheckFailed => '重複を確認できませんでした';

  @override
  String scanProductFrom(String brand) {
    return '$brandのスキャンした商品';
  }

  @override
  String get scanProductNoName => 'この商品には買い物リストに追加できる名前がありません。';

  @override
  String communityUsedInRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピで使用',
    );
    return '$_temp0';
  }

  @override
  String communityPhotosNotDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の写真をダウンロードできませんでした',
    );
    return '$_temp0';
  }

  @override
  String communityRecipesSelected(int selected, int total) {
    return '$total件中$selected件を選択';
  }

  @override
  String get communityPublishUnderReview => '公開内容は審査中です。承認後に表示されます。';

  @override
  String communityTagsSelected(int count, int max) {
    return 'タグ $count/$max 件を選択中';
  }

  @override
  String communityPublishPhotosRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count枚の写真がモデレーションで承認されず、次のレシピから除外されました:',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishPhotosFailedTitle => '一部の写真をアップロードできませんでした';

  @override
  String get communityPublishPhotosFailedBody => '何も公開されていません。次のレシピの写真をアップロードできませんでした:';

  @override
  String get communityRetryFailedPhotos => '失敗した写真を再試行';

  @override
  String communityPublishRateLimitWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'アップロード上限に達しました。$seconds秒後に再開します',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishServerBusy => '別のアップロードを処理中です。数分後にもう一度お試しください。';

  @override
  String get communityPublishDailyLimit => '本日の写真アップロード上限を超えてしまいます。明日もう一度お試しいただくか、写真なしで公開してください。';

  @override
  String get communityFeedLoadMoreFailed => '続きを読み込めませんでした';

  @override
  String get notifDownloadsOffer => 'ダウンロードを通知する';

  @override
  String get notifDownloadsOn => '誰かがダウンロードすると通知が届きます。';

  @override
  String get notifPermissionDenied => 'Recipe Spellbook の通知がオフになっています。端末の設定でオンにしてください。';

  @override
  String get notifPushUnavailable => 'この端末を通知用に登録できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get signInFailed => 'サインインできませんでした。もう一度お試しください。';

  @override
  String get signInTransferExpired => 'もう一方の端末からのサインインは期限切れです。この端末でもう一度サインインしてください。';

  @override
  String get paywallPurchasePending => '購入を処理しています。ストアで確認され次第、プレミアムが有効になります。';

  @override
  String get syncNotInPlan => 'ご利用のプランにはクラウド同期が含まれていません';

  @override
  String transferRowsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の項目をこの端末に保存できませんでした。',
    );
    return '$_temp0もう一度試すには、1 日以内に同じコードを再入力してください。';
  }

  @override
  String backupPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'バックアップを保存しましたが、$count 枚の写真が含まれていません。',
    );
    return '$_temp0クラウドにしかない写真にはインターネット接続が必要です。接続してからもう一度バックアップを作成すると含まれます。';
  }

  @override
  String get deleteAllDataAccountFailed => 'アカウントを削除できなかったため、何も削除されていません。インターネット接続を確認して、もう一度お試しください。';

  @override
  String get addRecipeSheetTitle => 'レシピを追加';

  @override
  String get addRecipeSheetSubtitle => 'Instagram、TikTok、ウェブサイトなど、どこからでもリンクを貼り付けてください。';

  @override
  String addRecipeSheetPlatformLink(String platform) {
    return '$platformのリンク';
  }

  @override
  String get addRecipeSheetLinkHint => 'レシピのリンクを貼り付け…';

  @override
  String get addRecipeSheetPasteFromClipboard => 'クリップボードからリンクを貼り付け';

  @override
  String get addRecipeSheetImportFromLink => 'リンクからレシピをインポート';

  @override
  String addRecipeSheetImportFrom(String platform) {
    return '$platformからインポート';
  }

  @override
  String get addRecipeSheetImportRecipe => 'レシピをインポート';

  @override
  String get addRecipeSheetOtherWay => 'または別の方法で';

  @override
  String get addRecipeSheetPhoto => '写真';

  @override
  String get addRecipeSheetPasteText => 'テキストを貼り付け';

  @override
  String get addRecipeSheetAi => 'AI';

  @override
  String get addRecipeSheetScan => 'スキャン';

  @override
  String get addRecipeSheetHowToImport => 'インポート方法';

  @override
  String get addRecipeSheetTypeItIn => '手入力する';

  @override
  String addRecipeSheetGrabbing(String platform) {
    return '$platformからレシピを取得中…';
  }

  @override
  String get addRecipeNothingToPaste => '貼り付けるものがありません。先にレシピのリンクをコピーしてください。';

  @override
  String get addRecipePasteLinkFirst => '先にレシピのリンクを貼り付けてください。';

  @override
  String get addRecipeNotALink => 'レシピのリンクではないようです。https://で始まるリンクを貼り付けるか、下の「テキストを貼り付け」を使ってください。';

  @override
  String get addRecipeNoRecipeInJson => 'そのJSONからレシピを読み取れませんでした。AIで作成したレシピには、下の「AI」を使ってください。';

  @override
  String get addRecipeInvalidJson => 'レシピのデータのようですが、有効なJSONではありません。全体をコピーして、もう一度お試しください。';

  @override
  String get addRecipeNoRecipeInText => 'そのテキストにはレシピが見つかりませんでした。長いレシピには、下の「テキストを貼り付け」を使ってください。';

  @override
  String get addRecipeLinkUnreachable => 'そのリンクに接続できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get addRecipeLinkNeedsLogin => 'そのページはログインが必要なため、読み取れません。公開されているリンクをお試しください。';

  @override
  String get addRecipeLinkNotFound => 'そのリンクが見つかりませんでした。URLをもう一度確認してください。';

  @override
  String get addRecipeLinkUnreadable => 'そのリンクからレシピを読み取れませんでした。別のリンクを試すか、下にレシピのテキストを貼り付けてください。';

  @override
  String addRecipeAddedToShopping(String item) {
    return '買い物リストに追加しました：$item';
  }

  @override
  String addRecipeAddToShoppingFailed(String error) {
    return '買い物リストに追加できませんでした：$error';
  }

  @override
  String get paywallHeadline => 'レシピやレシピ本などを\n家族と同期しよう';

  @override
  String get recipeEnhanceWithAi => 'AIで改善';

  @override
  String featureGateRequiresTier(String tier) {
    return '$tier以上のプランが必要です';
  }

  @override
  String featureGateUpgradeBody(String tier, String feature) {
    return 'この機能には$tier以上のプランが必要です。アップグレードすると、$featureなどが使えるようになります。';
  }

  @override
  String get gatedFeatureCreatorPage => 'クリエイターページ';

  @override
  String get gatedFeatureCustomDomain => 'カスタムドメイン';

  @override
  String get storageLimitReachedTitle => 'ストレージの上限に達しました';

  @override
  String storageLimitReachedBody(String used, String limit) {
    return '上限$limitのうち$used MBを使用しています。写真を削除するか、アップグレードしてストレージを増やしてください。';
  }

  @override
  String get familySheetPermCanEdit => '編集可';

  @override
  String get familySheetPermCanEditDesc => 'レシピの追加と編集';

  @override
  String get familySheetPermViewOnly => '閲覧のみ';

  @override
  String get familySheetPermViewOnlyDesc => '変更はできません';

  @override
  String get familySheetPermEditItems => 'アイテムを編集';

  @override
  String get familySheetPermEditItemsDesc => '追加、削除、チェック';

  @override
  String get familySheetPermCheckItems => 'チェックのみ';

  @override
  String get familySheetPermCheckItemsDesc => 'アイテムにチェックを付けるだけ';

  @override
  String get familySheetCollaborateLive => 'リアルタイムで共同編集';

  @override
  String get familySheetInviteViewCookbook => 'このレシピ本の閲覧に招待';

  @override
  String get familySheetInviteEditCookbook => 'このレシピ本の閲覧や編集に招待';

  @override
  String get familySheetCookbookNeedsPlan => 'レシピ本のリアルタイム共同編集にはサブスクリプションが必要です。買い物リストの共有は無料です。';

  @override
  String get familySheetPeopleWithAccess => 'アクセスできるユーザー';

  @override
  String get familySheetInviteWithLink => 'リンクで招待';

  @override
  String get familySheetCreateInviteLink => '招待リンクを作成';

  @override
  String get familySheetSendCopy => 'コピーを送る';

  @override
  String get familySheetSendCopySubtitle => '相手がインポートできる1回限りのスナップショット（24時間で期限切れ）';

  @override
  String get familySheetInviteCopied => '招待リンクをコピーしました。誰にでも送れます。';

  @override
  String get familySheetAnyoneCanJoin => 'このリンクを知っている人は誰でも参加できます';

  @override
  String get enhanceCopied => 'コピーしました！ChatGPT、Claude、その他のAIに貼り付けてください。';

  @override
  String get enhanceRecipeUpdated => 'レシピを更新しました。';

  @override
  String enhanceUpdateFailed(String error) {
    return 'レシピを更新できませんでした：$error';
  }

  @override
  String get enhanceBackToEdit => '編集に戻る';

  @override
  String get enhanceLoadFailed => 'このレシピを読み込めませんでした。';

  @override
  String get enhanceIntroTitle => 'お好きなAIでこのレシピを整える';

  @override
  String get enhanceIntroBody => 'セクション見出しを追加し、各手順に正確な分量を書き込み、書式を整えます。材料や作り方は変わりません。写真、評価、メモもそのまま残ります。';

  @override
  String get enhanceStep1Title => 'レシピと指示文をコピー';

  @override
  String get enhanceCopyButton => 'レシピとプロンプトをコピー';

  @override
  String get enhanceStep2Title => 'ChatGPT、Claude、その他のAIに貼り付け';

  @override
  String get enhanceStep2Body => 'AIが更新されたレシピのJSONを返します。そのJSONをコピーしてください。';

  @override
  String get enhanceStep3Title => 'AIが返したJSONをここに貼り付け';

  @override
  String get enhancePreviewChanges => '変更をプレビュー';

  @override
  String get enhanceAccept => '承認してレシピを更新';

  @override
  String enhanceSectionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$countセクション',
    );
    return '$_temp0';
  }

  @override
  String enhanceIngredientCount(int before, int after) {
    return '材料 $before → $after';
  }

  @override
  String enhanceStepCount(int before, int after) {
    return '手順 $before → $after';
  }

  @override
  String get enhanceCourseAdded => 'コースが追加されました';

  @override
  String get enhanceCategoryAdded => 'カテゴリが追加されました';

  @override
  String get enhanceFormattingRefined => '書式が整えられました';

  @override
  String get enhanceWhatChanged => '変更点';

  @override
  String get enhanceIngredientCountWarning => 'ご注意：材料の数が変わりました。承認する前に、抜けているものがないか確認してください。';

  @override
  String get enhanceResult => '結果';

  @override
  String get enhanceCompare => '比較';

  @override
  String get enhanceAdded => '追加';

  @override
  String get enhanceRemoved => '削除';

  @override
  String aiRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピが見つかりました',
    );
    return '$_temp0';
  }

  @override
  String get aiCopyPromptHelp => 'このプロンプトをコピーし、レシピと一緒にお好きなAI（ChatGPT、Claude、Gemini）に貼り付けてから、返ってきた回答を下に貼り付けてください。';

  @override
  String get aiWeirdFormatTip => '変わった形式のレシピがありますか？このプロンプトと一緒に無料のAI（ChatGPT、Claudeなど）に貼り付ければ、変換してくれます。スプレッドシート、メール、スクリーンショットなどにも使えます！';

  @override
  String get aiPasteResponseTitle => 'AIの回答を貼り付け';

  @override
  String get aiTipsBody => 'どのAIでも使えます。レシピの写真を撮って、プロンプトと一緒に貼り付けることもできます。JSONにエラーがある場合は、AIに修正を頼んでください。';

  @override
  String get nutriSheetReviewTitle => '栄養の確認';

  @override
  String get nutriSheetReviewHint => '下の材料をタップすると、USDAの照合先を変更したり、値を手動で入力したりできます。';

  @override
  String nutriSheetManuallyEdited(int count) {
    return '$count件を手動で編集';
  }

  @override
  String nutritionCalCount(int count) {
    return '$count kcal';
  }

  @override
  String get nutritionCalUnit => 'kcal';

  @override
  String get nutriSheetTapIngredientHint => '材料をタップすると、USDAの照合先を変更したり、栄養を手動で入力したりできます。';

  @override
  String nutriSheetResultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の結果が見つかりました',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalPerServing(int count) {
    return '1人分あたり$count kcal';
  }

  @override
  String get nutriSheetLinkedRecipe => 'リンクレシピ';

  @override
  String nutriSheetRecipesLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピをリンク済み',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalTotal(int count) {
    return '合計$count kcal';
  }

  @override
  String get nutriSheetNoData => '栄養データなし';

  @override
  String nutriSheetFromRecipe(String recipe) {
    return '$recipeの栄養データ';
  }

  @override
  String get nutriSheetFromLinkedRecipe => 'リンクレシピの栄養データ';

  @override
  String get nutriSheetNoDataOpenRecipe => '栄養データがありません。先にレシピを開いて計算してください。';

  @override
  String get nutriSheetRecipeScale => 'レシピの倍率';

  @override
  String get nutriSheetRecipeScaleHint => 'この材料には、リンクレシピをどのくらい使いますか？';

  @override
  String get nutritionFactsTitle => '栄養成分表示';

  @override
  String get recipeEditDetailedNutrition => '詳しい栄養成分';

  @override
  String get listGenExitBody => '買い物リストジェネレーターを終了しますか？保存していない変更は失われます。';

  @override
  String get listGenChooseLinked => 'リンクレシピを選択';

  @override
  String get listGenChooseLinkedBody => '複数のレシピにリンクしている材料があります。含めるものを選んでください。';

  @override
  String get listGenSelectIngredients => '材料を選択';

  @override
  String get listGenReviewAdd => '確認して追加';

  @override
  String listGenInRecipe(String recipe) {
    return '$recipeの材料';
  }

  @override
  String listGenLinksTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピにリンクしています。含めるものを選んでください：',
    );
    return '$_temp0';
  }

  @override
  String listGenSelectedOf(int selected, int total) {
    return '$total種中$selected種の材料';
  }

  @override
  String get listGenLinkedBadge => 'リンク';

  @override
  String get listGenPantryBadge => 'パントリー';

  @override
  String listGenSeeBelow(String title) {
    return '下の「$title」を参照';
  }

  @override
  String get shoppingSharingStopped => '共有を停止しました';

  @override
  String get shoppingStopSharingOnly => '共有だけを停止';

  @override
  String get shoppingShopOnInstacart => 'Instacartで購入';

  @override
  String shoppingNamedItemRemoved(String name) {
    return '$nameを削除しました';
  }

  @override
  String get exportLinkedTitle => 'リンクレシピもエクスポートしますか？';

  @override
  String exportLinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このレシピには$count件のリンクレシピがあります：',
    );
    return '$_temp0';
  }

  @override
  String get exportLinkedQuestion => 'インポートしたときにリンクが保たれるよう、これらもエクスポートに含めますか？';

  @override
  String exportOnlyRecipe(String title) {
    return '$titleのみ';
  }

  @override
  String get exportLinkedAll => 'すべてエクスポート';

  @override
  String get pdfLinkedRecipes => 'リンクレシピ';

  @override
  String taxonomyCourseExists(String name) {
    return 'コース「$name」はすでに存在します';
  }

  @override
  String taxonomyCategoryExists(String name) {
    return 'カテゴリ「$name」はすでに存在します';
  }

  @override
  String taxonomyCreateError(String error) {
    return '作成中にエラーが発生しました：$error';
  }

  @override
  String get shareViewerLiveCollab => 'リアルタイム共同編集';

  @override
  String get shareViewerAddedToLists => 'マイリストに追加しました';

  @override
  String get cookbookPeopleTitle => 'このレシピ本のメンバー';

  @override
  String cravingMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ あと$countステップ',
    );
    return '$_temp0';
  }

  @override
  String authSignedInAs(String name) {
    return '$nameとしてサインイン中';
  }

  @override
  String get authSignedOut => 'サインアウトしました';

  @override
  String get accountStatFollowers => 'フォロワー';

  @override
  String get accountStatFollowing => 'フォロー中';

  @override
  String get settingsSwitchedToImported => 'インポートしたレシピ本に切り替えました';

  @override
  String get resetFailedNothingDeleted => 'リセットに失敗しました。データは削除されていません。';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$total件中$selected件';
  }

  @override
  String get platformStripSemantics => 'Instagram、TikTok、YouTube、Pinterest、あらゆるレシピサイトに対応';

  @override
  String get previewRecipeTitle => 'おばあちゃん自慢のチョコレートケーキ';

  @override
  String get previewRecipeIngredients => '小麦粉 2カップ、砂糖 1カップ、卵 3個';

  @override
  String get previewIngredientFlour => '• 中力粉 2カップ';

  @override
  String get previewIngredientVanilla => '• バニラエッセンス 小さじ1';

  @override
  String get themePreviewRecipe => 'バターチキンカレー';

  @override
  String get themePreviewPrimary => 'プライマリ';

  @override
  String get themePreviewSecondary => 'セカンダリ';

  @override
  String get nutriSheetEditedStatus => '手動で編集済み';

  @override
  String get nutriSheetZeroWater => '水、カロリーなし';

  @override
  String get nutriSheetZeroBones => 'だし用の骨、食べません';

  @override
  String get nutriSheetZeroNotEaten => '食べないもの、カロリーなし';

  @override
  String get nutriSheetZeroToTaste => 'お好みで、計算するほどの量ではありません';

  @override
  String get nutriSheetZeroPinch => 'ひとつまみ、計算するほどの量ではありません';

  @override
  String nutriSheetLinkedNoNutrition(String title) {
    return '$title：栄養データなし';
  }

  @override
  String get productReportMismatch => 'ラベルと違いますか？確認・修正';

  @override
  String get clipScreenTitle => 'ブラウザからのレシピ';

  @override
  String get clipChooseCookbookTitle => 'どのレシピ本に保存しますか？';

  @override
  String get clipChooseCookbookMessage => 'ブラウザから届いたレシピの保存先となるレシピ本を選んでください。';

  @override
  String get clipNoCookbook => 'レシピを保存できるレシピ本がありません。レシピ本を作成してから、もう一度レシピを保存してください。';

  @override
  String get webClipperGuideTitle => 'ウェブクリッパー';

  @override
  String get webClipperGuideSubtitle => 'Chrome、Edge、Brave、Firefoxからワンクリックでレシピを保存';

  @override
  String get webClipperStep1Title => '拡張機能を追加';

  @override
  String get webClipperStep1Desc => 'パソコンのChrome、Edge、Brave、FirefoxにRecipe Spellbook Web Clipperをインストールします。';

  @override
  String get webClipperStep2Title => 'レシピを開く';

  @override
  String get webClipperStep2Desc => 'そのブラウザで任意のレシピページを開きます。';

  @override
  String get webClipperStep3Title => 'Saveをクリック';

  @override
  String get webClipperStep3Desc => 'ツールバーのRecipe Spellbookボタンをクリックし、Saveをクリックします。またはページを右クリックして「Save to Recipe Spellbook」を選びます。';

  @override
  String get webClipperStep4Title => '確認して保存';

  @override
  String get webClipperStep4Desc => 'ブラウザでRecipe Spellbookを開くことを許可し、レシピ本を選んでプレビューからレシピを保存します。';

  @override
  String get webClipperTip => 'WindowsとMac版のRecipe Spellbookアプリで使えます。拡張機能はクリックしたときだけページを読み取り、どのサーバーにも何も送信しません。';

  @override
  String get webClipperGetExtension => '拡張機能を入手';

  @override
  String get videoImportFromDescription => '動画の説明文から';

  @override
  String get videoImportFromCaptions => '字幕から';

  @override
  String get videoImportCheckText => '動画のテキストから読み取りました。保存する前に材料と手順を確認してください。';

  @override
  String get videoImportNoRecipeTitle => '文字のレシピが見つかりません';

  @override
  String get videoImportNoRecipeBody => '動画の説明文に材料が書かれていません。AIインポートなら動画のテキストを読み取ってレシピにできます。';

  @override
  String get videoImportUseAi => 'AIインポートを使う';

  @override
  String get videoImportNoRecipe => 'この動画の説明文と字幕にレシピが見つかりませんでした。';

  @override
  String get videoImportUnavailable => 'この動画は非公開、削除済み、または利用できません。';

  @override
  String videoImportRateLimited(String platform) {
    return '$platformが現在リクエストを制限しています。数分後にもう一度お試しください。';
  }

  @override
  String videoImportOffline(String platform) {
    return '$platformに接続できませんでした。インターネット接続を確認して、もう一度お試しください。';
  }

  @override
  String videoImportTimedOut(String platform) {
    return '$platformの応答に時間がかかりすぎました。もう一度お試しください。';
  }

  @override
  String videoImportBlocked(String platform) {
    return '$platformがこの動画の読み取りを許可しませんでした。説明文をコピーして「テキストを貼り付け」を使ってください。';
  }

  @override
  String get videoImportInstagramBlocked => 'Instagramがこの投稿のキャプションを公開しませんでした。投稿を開いてキャプションをコピーし、「テキストを貼り付け」を使ってください。';

  @override
  String get videoImportUnreadable => 'この動画のページを読み取れませんでした。後でもう一度お試しいただくか、説明文をコピーして「テキストを貼り付け」を使ってください。';

  @override
  String get aiVideoTextIncluded => '動画のテキストはプロンプトと一緒にコピーされます。両方をAIチャットに貼り付け、その回答を下に貼り付けてください。';

  @override
  String get plannedServingsHeading => '何人分';

  @override
  String plannedServingsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人',
    );
    return '$_temp0';
  }

  @override
  String get plannedServingsRecipeDefault => 'レシピの分量';

  @override
  String plannedServingsAsWritten(String servings) {
    return 'レシピ通り：$servings';
  }

  @override
  String plannedServingsBadge(int count) {
    return '$count人分';
  }

  @override
  String get plannedServingsSaveUsual => 'いつもの人数として保存';

  @override
  String get plannedServingsUsual => 'いつもの人数';

  @override
  String get plannedServingsFewer => '人数を減らす';

  @override
  String get plannedServingsMore => '人数を増やす';

  @override
  String get settingsHouseholdServings => '世帯人数';

  @override
  String get settingsHouseholdServingsUnset => '各レシピの分量';

  @override
  String get settingsHouseholdServingsHint => '献立に追加する食事はこの人数から始まり、買い物リストもそれに合わせて調整されます。';

  @override
  String get cookbookUpdateAvailable => '更新があります';

  @override
  String get cookbookUpdateBannerBody => 'ダウンロードした後に、クリエイターがこのレシピ本を変更しました。';

  @override
  String get cookbookUpdateReview => '確認する';

  @override
  String cookbookUpdateSheetTitle(String name) {
    return '「$name」を更新';
  }

  @override
  String get cookbookUpdateChecking => '変更点を確認しています…';

  @override
  String get cookbookUpdateLoadFailed => '更新を読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get cookbookUpdateUpToDate => 'このレシピ本はすでに最新です。';

  @override
  String cookbookUpdateNewRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しいレシピ $count件',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateChangedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '変更されたレシピ $count件',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateRemovedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'クリエイターが削除したレシピ $count件',
    );
    return '$_temp0';
  }

  @override
  String get cookbookUpdateNewDetails => 'クリエイターによる新しいタイトルまたは説明';

  @override
  String get cookbookUpdateWillUpdate => '新しいバージョンに更新されます';

  @override
  String get cookbookUpdateYoursDiffers => 'あなたのコピーには独自の変更があります';

  @override
  String get cookbookUpdateKeepMine => '自分のものを残す';

  @override
  String get cookbookUpdateUseNew => '新しいバージョンを使う';

  @override
  String get cookbookUpdateRemovedHint => 'ゴミ箱に移すものにチェックを入れてください。それ以外はレシピ本に残ります。';

  @override
  String get cookbookUpdateApply => 'レシピ本を更新';

  @override
  String get cookbookUpdateSkip => '今回の更新をスキップ';

  @override
  String get cookbookUpdateApplying => 'レシピ本を更新しています…';

  @override
  String cookbookUpdateDone(String name) {
    return '「$name」は最新です';
  }

  @override
  String get cookbookUpdateFailed => '更新を保存できませんでした。レシピ本は変更されていません。';

  @override
  String get widgetTodaysMealsTitle => '今日の食事';

  @override
  String get widgetTodaysMealsEmpty => '今日の予定はありません';

  @override
  String get widgetTodaysMealsDescription => '今日予定している食事です。タップするとレシピが開きます。';

  @override
  String get widgetShoppingListTitle => '買い物リスト';

  @override
  String get widgetShoppingListEmpty => 'リストは空です';

  @override
  String get widgetShoppingListDescription => '買い物リストでまだ買っていないものです。';

  @override
  String get pantryCookTitle => '何が作れる？';

  @override
  String get pantryCookHomeEmpty => 'パントリーにあるものを追加して、作れるレシピを見つけましょう';

  @override
  String get pantryCookHomeSetUp => '食材を追加';

  @override
  String get pantryCookHomeOpen => 'レシピを見る';

  @override
  String pantryCookHomeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件すぐ作れます',
      zero: 'すぐ作れるレシピはまだありません',
    );
    return '$_temp0';
  }

  @override
  String pantryCookHomeFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと1〜2品で作れるのは$count件',
    );
    return '$_temp0';
  }

  @override
  String pantryCookItemsInPantry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'パントリーに$count品',
      zero: 'パントリーは空です',
    );
    return '$_temp0';
  }

  @override
  String pantryCookRecipesUsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピで使えます',
      zero: '使えるレシピはまだありません',
    );
    return '$_temp0';
  }

  @override
  String get pantryCookEditPantry => 'パントリーを編集';

  @override
  String get pantryCookEmptyTitle => 'パントリーには何がありますか？';

  @override
  String get pantryCookEmptyBody => '手元にある食材を追加すると、今すぐ作れるレシピと、ほかのレシピに足りないものがわかります。';

  @override
  String get pantryCookFilterAll => 'すべて';

  @override
  String get pantryCookFilterReady => 'すぐ作れる';

  @override
  String get pantryCookFilterFew => 'あと1〜2品';

  @override
  String get pantryCookAllCourses => 'すべてのコース';

  @override
  String get pantryCookAllCookbooks => 'すべてのレシピ本';

  @override
  String pantryCookCookbookCount(int count, int total) {
    return '$total件中$count件';
  }

  @override
  String get pantryCookNoResults => 'パントリーの食材を使うレシピはまだありません';

  @override
  String get pantryCookNoResultsHint => '手元にあるものをもう少し追加すると、ここにレシピが表示されます。';

  @override
  String get pantryCookNoFilterResults => 'この条件に合うレシピはありません';

  @override
  String pantryCookCovered(int covered, int total) {
    return '$total品中$covered品がパントリーにあります';
  }

  @override
  String get pantryCookMissingLabel => '不足:';

  @override
  String pantryCookHaveIt(String item) {
    return '$itemはありますか？タップしてパントリーに追加';
  }

  @override
  String pantryCookMoreMissing(int count) {
    return 'ほか$count品';
  }

  @override
  String get pantryCookAddMissing => '不足分を追加';

  @override
  String get pantryCookAddMissingTooltip => '不足分を買い物リストに追加';

  @override
  String pantryCookAddedToPantry(String item) {
    return '$itemをパントリーに追加しました';
  }

  @override
  String get pantryCookRecentlyBought => '最近買ったもの';

  @override
  String get pantryCookAddAll => 'すべて追加';

  @override
  String get pantryCookAlwaysHave => '常備品';

  @override
  String get pantryCookAlwaysHaveHint => 'どのレシピでも数えないので、不足として表示されません。';

  @override
  String get pantryCookAddBasicHint => '常備品を追加';

  @override
  String get pantryCookPaletteSubtitle => '手元の食材で作れるレシピ';

  @override
  String get pantryCookSeeRecipes => '作れるものを見る';

  @override
  String get dinnerTitle => '今日の夕食は何にする？';

  @override
  String get dinnerShowOthers => 'ほかの候補';

  @override
  String get dinnerPlannerSuggestions => 'おすすめ';

  @override
  String get dinnerReasonAllInPantry => '材料はすべてパントリーに';

  @override
  String dinnerReasonFavouriteWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks週間作っていないお気に入り',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonFavourite => 'お気に入りのひとつ';

  @override
  String dinnerReasonMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '買うのは$count品だけ',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonQuick(int minutes) {
    return '時短: $minutes分';
  }

  @override
  String dinnerReasonLastMade(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '最後に作ったのは$weeks週間前',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonNotOpened(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks週間開いていません',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonRated(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '評価: 星$starsつ',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonNew => 'まだ作っていません';

  @override
  String get dinnerReasonFromLibrary => 'あなたのレシピ本から';

  @override
  String get pantryNowTitle => '今あるもの';

  @override
  String get pantryNowHint => '今手元にあるもの。買い物のあとは空にして、買ったものを追加しましょう。';

  @override
  String get pantryClearNow => 'すべて消去';

  @override
  String get pantryClearNowTitle => '今あるものをすべて消去しますか？';

  @override
  String pantryClearNowMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件を削除します。常備品のリストはそのまま残ります。',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日前に追加',
      one: '昨日追加',
      zero: '今日追加',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間前に追加',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日前に冷凍',
      one: '昨日冷凍',
      zero: '今日冷凍',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間前に冷凍',
    );
    return '$_temp0';
  }

  @override
  String get pantryMoveToFreezer => '冷凍庫に入れる';

  @override
  String get pantryTakeOutOfFreezer => '冷凍庫から出す';

  @override
  String get pantryMakeAlwaysHave => '常備品に移動';

  @override
  String pantryMovedToAlwaysHave(String item) {
    return '$itemを常備品に移動しました';
  }

  @override
  String get pantryFreezerSection => '冷凍庫';

  @override
  String get pantryStillHaveTitle => 'まだありますか？';

  @override
  String get pantryStillHaveHint => '使い切ったか傷んでいる可能性があります。まだあるものは残しましょう。';

  @override
  String get pantryKeep => '残す';

  @override
  String get pantryRemoveThese => 'これらを削除';

  @override
  String pantryItemsToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '確認するもの$count件',
    );
    return '$_temp0';
  }

  @override
  String get pantryCommonButton => 'よく使う食材を追加';

  @override
  String get pantryCommonTitle => 'よく使う食材';

  @override
  String get pantryCommonHint => 'キッチンにあるものにチェックして、まとめて追加しましょう。';

  @override
  String get pantryCommonAlwaysHint => '常備品：不足として数えません。小麦粉、スパイス、油に最適。';

  @override
  String get pantryCommonNowHint => '今あるもの：使い切るまで数えます。生鮮食品に最適。';

  @override
  String get pantryCommonSelectAll => 'すべて選択';

  @override
  String get pantryCommonSelectNone => '選択を解除';

  @override
  String pantryCommonAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の食材を追加',
      zero: '追加',
    );
    return '$_temp0';
  }

  @override
  String pantryCommonAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count個の食材を追加しました',
    );
    return '$_temp0';
  }

  @override
  String get pantryPackBaking => '粉と製菓材料';

  @override
  String get pantryPackSpices => 'スパイスと調味料';

  @override
  String get pantryPackHerbs => '乾燥ハーブ';

  @override
  String get pantryPackOils => '油と酢';

  @override
  String get pantryPackSauces => 'ソースと調味料';

  @override
  String get pantryPackGrains => '米、穀物、パスタ';

  @override
  String get pantryPackCanned => '缶詰とだし';

  @override
  String get pantryPackFridge => '冷蔵庫の定番';

  @override
  String get pantryPackFresh => '生鮮の定番';

  @override
  String get pantryMoveToNow => '今あるものに移動';

  @override
  String get moreKitchen => 'キッチン';

  @override
  String get moreMyPantrySubtitle => '今あるものと常備品';

  @override
  String get faqPantryTitle => 'パントリーの使い方';

  @override
  String get faqPantrySubtitle => '手元の食材を管理して、作れる料理を見つけましょう';

  @override
  String get faqPantryStep1Title => 'パントリーを開く';

  @override
  String get faqPantryStep1Desc => '画面下の「その他」をタップし、「私のパントリー」を開きます。「何が作れる？」はそのすぐ上と、ホーム画面にもあります。';

  @override
  String get faqPantryStep2Title => '手元にあるものを追加';

  @override
  String get faqPantryStep2Desc => '手元にあるものを入力してチェックをタップします。卵, 牛乳, バター のようにカンマで区切れば、まとめて追加できます。';

  @override
  String get faqPantryStep3Title => 'よく使う食材を追加';

  @override
  String get faqPantryStep3Desc => '「よく使う食材を追加」をタップして、あるものにチェックを入れるか、「すべて選択」でグループごと選びます。小麦粉やスパイスなどめったに切らさないものは「常備品」、生鮮食品は「今あるもの」を選びましょう。';

  @override
  String get faqPantryStep4Title => '今あるものと常備品';

  @override
  String get faqPantryStep4Desc => '「今あるもの」は今週手元にあるもので、追加した日も表示されます。ピンをタップすると常備品に移動、雪のマークは冷凍庫に入れたときに使います。';

  @override
  String get faqPantryStep4Tip => '常備品は不足として数えないので、それを使うレシピもすぐ作れる扱いになります。';

  @override
  String get faqPantryStep5Title => '買い物のあとで';

  @override
  String get faqPantryStep5Desc => '「すべて消去」をタップして「はい」を選び、買ってきたものを追加します。常備品のリストはそのままです。';

  @override
  String get faqPantryStep6Title => 'まだありますか？';

  @override
  String get faqPantryStep6Desc => 'しばらくすると、生鮮食品について確認されます。肉は約3日、ほとんどの野菜は約1週間です。まだあれば「残す」、なければ削除します。冷凍したものは約6か月もちます。';

  @override
  String get faqPantryStep7Title => '作れる料理を見る';

  @override
  String get faqPantryStep7Desc => '「何が作れる？」には、今すぐ作れるレシピから順に表示されます。「不足分を追加」で買い物リストに入れられます。';

  @override
  String get faqPantryQTitle => '「今あるもの」と「常備品」の違いは？';

  @override
  String get faqPantryQSubtitle => 'パントリーの2つのリスト';

  @override
  String get faqPantryQAnswer => '「今あるもの」は牛乳、卵、肉など使えばなくなる食材です。しばらくすると確認され、買い物のあとにまとめて消去できます。「常備品」は塩、小麦粉、スパイス、油などめったに切らさないもので、不足として数えられることも消去されることもありません。';

  @override
  String get pantryHowItWorks => '使い方';

  @override
  String get shoppingPutAway => 'しまう';

  @override
  String shoppingPutAwayDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件をパントリーに追加しました',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPutAwayClear => 'リストから削除';

  @override
  String get shoppingPutAwayNothing => 'チェックした中にパントリーに入れるものはありません';

  @override
  String get guidesTipTitle => 'はじめての方へ';

  @override
  String get guidesTipBody => '画像付きの短いガイドで、すべての使い方がわかります。';

  @override
  String get guidesTipOpen => 'ガイドを見る';

  @override
  String get faqPlanTitle => '1週間の献立と買い物のしかた';

  @override
  String get faqPlanSubtitle => '献立を立て、買い物リストを作り、買ったものをしまう';

  @override
  String get faqPlanStep1Title => 'プランナーを開く';

  @override
  String get faqPlanStep1Desc => '画面下の「プランナー」をタップし、上で日付を選んで「食事を追加」をタップします。';

  @override
  String get faqPlanStep2Title => '食事と人数を選ぶ';

  @override
  String get faqPlanStep2Desc => '朝食・昼食・夕食を選び、何人分作るかを決めてからレシピをタップします。買い物リストの量は人数に合わせて変わります。';

  @override
  String get faqPlanStep3Title => '1週間をひと目で';

  @override
  String get faqPlanStep3Desc => '予定した食事は、その日に人数分の数と一緒に表示されます。タップするとレシピが開きます。';

  @override
  String get faqPlanStep4Title => '買い物リストを作る';

  @override
  String get faqPlanStep4Desc => '「買い物」をタップします。レシピに必要なものがすべて並び、パントリーにあるものはチェックが外れています。「確認して追加」をタップします。';

  @override
  String get faqPlanStep4Tip => 'パントリーを最新にしておけば、買い物リストは自然に短くなります。';

  @override
  String get faqPlanStep5Title => '買い物をする';

  @override
  String get faqPlanStep5Desc => 'リストは売り場ごとに並んでいます。カートに入れたら、横の丸をタップします。';

  @override
  String get faqPlanStep6Title => 'しまう';

  @override
  String get faqPlanStep6Desc => '家に帰ったら、チェック済みの上にある「しまう」をタップします。食材が今日の日付でパントリーに入ります。';

  @override
  String get faqPlanStep7Title => 'リストを空にする';

  @override
  String get faqPlanStep7Desc => 'メッセージの「リストから削除」でチェック済みを消すか、あとで削除します。';

  @override
  String get faqCommTitle => 'コミュニティからクックブックを入手する方法';

  @override
  String get faqCommSubtitle => '無料のクックブックをダウンロードし、自分のものも共有';

  @override
  String get faqCommStep1Title => 'コミュニティを開く';

  @override
  String get faqCommStep1Desc => '画面下の「コミュニティ」をタップし、「クックブック」を開くと、レシピ単体ではなくクックブック全体が見られます。';

  @override
  String get faqCommStep2Title => 'クックブックをダウンロード';

  @override
  String get faqCommStep2Desc => 'クックブックを開いて「全件のレシピをダウンロード」をタップします。一部だけなら「個別のレシピを選択」を使います。';

  @override
  String get faqCommStep2Tip => 'ダウンロードしたクックブックを作者が改善すると、アプリが新しい版を案内し、あなたの変更はそのまま残ります。';

  @override
  String get faqCommStep3Title => '保存先を選ぶ';

  @override
  String get faqCommStep3Desc => 'ダウンロードの横の矢印で、「新しいクックブック」として保存するか「既存のクックブック」に追加するかを選びます。';

  @override
  String get faqCommStep4Title => 'ダウンロード前に見る';

  @override
  String get faqCommStep4Desc => 'レシピをタップすると内容をさっと確認でき、「レシピ全体を表示」で全部見られます。';

  @override
  String get faqCommStep5Title => '自分のものを共有';

  @override
  String get faqCommStep5Desc => '「公開」をタップすると、自分のクックブックやレシピをみんなと共有できます。サインインが必要です。';

  @override
  String get bulkNutritionAction => '栄養素を計算';

  @override
  String get bulkNutritionCookbookSubtitle => 'このレシピ本のレシピに栄養価を入れます';

  @override
  String get bulkNutritionAllCookbooks => 'すべてのレシピ本';

  @override
  String get bulkNutritionLibraryTitle => 'すべてのレシピの栄養素を計算';

  @override
  String get bulkNutritionLibrarySubtitle => 'すべてのレシピ本のレシピに栄養価を入れます';

  @override
  String bulkNutritionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '栄養価がまだないレシピ: $count件',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '栄養価があるレシピ: $count件',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'そのうち$count件は手入力、またはレシピに付いていた値です',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoRecipes => '計算するレシピがありません。';

  @override
  String get bulkNutritionOnlyMissing => '栄養価がないレシピのみ';

  @override
  String get bulkNutritionOnlyMissingHint => 'すでにある栄養価はそのまま残ります。';

  @override
  String get bulkNutritionAll => 'すべてのレシピ';

  @override
  String get bulkNutritionAllHint => 'すべてのレシピを計算し直し、手入力した値も含めて栄養価を置き換えます。';

  @override
  String bulkNutritionProgress(int current, int total) {
    return '$total件中$current件目を計算中';
  }

  @override
  String get bulkNutritionStop => '停止';

  @override
  String get bulkNutritionStopped => '停止しました。ここまでに計算したレシピは保存されています。';

  @override
  String bulkNutritionCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを計算しました',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピをスキップしました',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExternalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほかのレシピ本のサブレシピ$count件を含みます',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionLowMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '材料の認識が70%未満のレシピ: $count件',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionNotCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '計算できなかったレシピ: $count件',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoIngredients => '材料がありません';

  @override
  String get bulkNutritionNoMatch => '認識できた材料がありません';

  @override
  String get pressBackAgainToExit => 'もう一度「戻る」を押すと終了します';

  @override
  String get mealPlanNextWeekend => '来週末';

  @override
  String shoppingAlreadyPlanned(String when) {
    return 'すでに献立にあります：$when';
  }

  @override
  String get communityPreviewViewFullRecipe => 'レシピ全体を表示';

  @override
  String plannerDateRange(String start, String end) {
    return '$start～$end';
  }

  @override
  String clearWeekRangeWarning(String start, String end) {
    return '$start～$endに計画された食事がすべて削除されます。元に戻せません。';
  }

  @override
  String shoppingDeleteSharedListConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このリストは$count人と共有されています。削除すると全員の同期が止まります。',
    );
    return '$_temp0';
  }

  @override
  String pantryCookFromPantry(String items) {
    return 'パントリーから：$items';
  }

  @override
  String pantryCookLineFrom(String ingredient, String items) {
    return '$ingredient：$items';
  }

  @override
  String get cookingStopTimer => 'タイマーを止める';

  @override
  String cookingStartTimerFor(String duration) {
    return '$durationのタイマーを開始';
  }

  @override
  String durationSeconds(int count) {
    return '$count秒';
  }

  @override
  String get notifChannelCookingTimers => '調理タイマー';

  @override
  String get notifChannelCookingTimersDesc => '調理モードのタイマーが終わったとき';

  @override
  String get communityFollowFailed => 'フォローを変更できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get communityPublishPhotosUnsupported => '一部の写真はこのデバイスで読み込めない形式（HEICなど）のため、次のレシピから除外されました:';

  @override
  String get communityPublishIncludeNotes => '自分のメモを含める';

  @override
  String get communityPublishIncludeNotesSubtitle => '各レシピに書いたメモを公開します。自分の星評価が公開されることはありません。';

  @override
  String get publicationsUpdateAllConfirmBody => 'それぞれ、この端末にあるクックブックのレシピで更新されます。写真は写真付きで公開したものだけに、メモは含めると選んだものだけに入ります。評価とダウンロード数は保持されます。';

  @override
  String get communityRepublishDetailsNotSaved => 'レシピは更新されましたが、新しいタイトル、説明、タグは保存されませんでした。マイ出版物からもう一度お試しください。';

  @override
  String get communityRepublishDetailsUnavailable => '公開のタイトル、説明、タグを読み込めなかったため、そのままになります。レシピは更新されます。';

  @override
  String get communitySaveRecipeFailed => 'レシピを保存できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get communityRecipeNoLongerAvailable => 'このレシピはコミュニティで公開されなくなりました。';

  @override
  String get communityLoadFailed => '読み込めませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get cookbookUpdateSourceGone => 'このレシピ本はコミュニティで公開されなくなったため、更新はありません。お手元のコピーはそのまま残ります。';

  @override
  String get communityDownloadSelectionChanged => 'クリエイターがこのレシピ本を変更しました。選択内容を確認して、もう一度お試しください。';

  @override
  String get communityReportFailed => '報告を送信できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String shareLinkPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'アップロードに時間がかかりすぎた写真$count枚はリンクに含まれていません。',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkFailedTitle => 'リンクを作成できませんでした';

  @override
  String get shareLinkFailedBody => '接続を確認してもう一度お試しいただくか、レシピをテキストで共有してください。';

  @override
  String get shareLinkShareAsText => 'テキストで共有';

  @override
  String get shareCookbookTooLarge => 'このレシピ本は1回限りのリンクには大きすぎます。レシピを1つずつ共有するか、レシピ本をコミュニティに投稿してください。';

  @override
  String get nutriSheetAmountNotWeighed => '分量を確認';

  @override
  String get nutriSheetLookupFailed => '調べられませんでした';

  @override
  String get fileImportEmpty => 'このファイルは空です。';

  @override
  String get fileImportUnsupported => 'この種類のファイルには対応していません。';

  @override
  String get fileImportNotText => 'このファイルは破損しているか、テキストファイルではありません。';

  @override
  String get fileImportRichText => 'この文書には文字がありません。レシピをプレーンテキストで保存して、もう一度お試しください。';

  @override
  String get fileImportUnknownXml => 'このXMLファイルは、アプリで読み込めるレシピのエクスポートではありません。';

  @override
  String get fileImportDamagedZip => 'このZIPファイルは破損しているか不完全です。もう一度エクスポートしてからお試しください。';

  @override
  String get fileImportOwnBackup => 'これはRecipe Spellbookのバックアップです。「設定」の「データをインポート」から復元してください。';

  @override
  String fileImportDamaged(String app) {
    return 'この$appファイルは破損しているか不完全です。もう一度エクスポートしてからお試しください。';
  }

  @override
  String fileImportNoRecipes(String app) {
    return 'このファイルには$appのレシピが含まれていません。';
  }

  @override
  String get fileImportTooLarge => 'このファイルは展開すると、アプリが一度に読み込める量を超えます。一度にエクスポートするレシピを減らしてからお試しください。';

  @override
  String importPdfRecipeNumbered(String name, int number) {
    return '$name レシピ$number';
  }

  @override
  String get aiImportPasteFirst => '先にAIの回答を貼り付けるか読み込んでください。';

  @override
  String aiImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピをインポートしました。',
    );
    return '$_temp0';
  }

  @override
  String aiImportErrInRecipe(int number, String problem) {
    return 'レシピ$number: $problem';
  }

  @override
  String get aiImportErrNoRecipes => 'レシピが見つかりません。回答には少なくとも1つのレシピが必要です。';

  @override
  String get aiImportErrInvalidJson => '有効なレシピのJSONではありません。回答全体をコピーしたか確認してください。';

  @override
  String get aiImportErrCutOff => '開いた括弧が閉じられていません。回答が途中で切れている可能性があります。';

  @override
  String aiImportErrOutsideBrackets(String field) {
    return '「$field」がレシピの括弧の外にあります。括弧か引用符が抜けているか、削除すべきコメントの可能性があります。';
  }

  @override
  String aiImportErrBlockUnreadable(int block, int count) {
    return '$count個中$block番目のブロックを読み込めませんでした。括弧か引用符が抜けている可能性があります。';
  }

  @override
  String get aiImportErrMissingTitle => '「title」フィールドがありません。';

  @override
  String get aiImportErrMissingIngredients => '「ingredients」リストがありません。';

  @override
  String get aiImportErrNoIngredients => '「ingredients」リストが空です。レシピには少なくとも1つの材料が必要です。';

  @override
  String aiImportErrIngredientInvalid(int number) {
    return '材料$numberが有効なオブジェクトではありません。';
  }

  @override
  String aiImportErrIngredientNoName(int number) {
    return '材料$numberに「name」がありません。';
  }

  @override
  String get aiImportErrMissingSteps => '「steps」リストがありません。';

  @override
  String get aiImportErrNoSteps => '「steps」リストが空です。レシピには少なくとも1つの手順が必要です。';

  @override
  String aiImportErrStepInvalid(int number) {
    return '手順$numberが有効なオブジェクトではありません。';
  }

  @override
  String aiImportErrStepNoInstruction(int number) {
    return '手順$numberに「instruction」がありません。';
  }

  @override
  String get barcodeDataSource => 'Open Food Factsのデータ（コミュニティ提供）';

  @override
  String barcodeDataUpdated(String date) {
    return '$date更新';
  }

  @override
  String get barcodeRecordIncomplete => 'このデータは不完全なようです。一部の情報が欠けているか、古い可能性があります。';

  @override
  String get importGuidePopularTag => '人気';

  @override
  String get importGuideOpenInApp => 'Recipe Spellbookで開く';

  @override
  String get importGuideReviewImport => '確認してインポート';

  @override
  String get importGuideExportRecipes => 'レシピをエクスポート';

  @override
  String importGuideOpenApp(String app) {
    return '$appを開く';
  }

  @override
  String importGuideExportAs(String format) {
    return '$formatでエクスポート';
  }

  @override
  String importGuideGoToSite(String site) {
    return '$siteにアクセス';
  }

  @override
  String importGuidePickFile(String file) {
    return 'Recipe Spellbook を開き、+ をタップして「ファイルを読み込む」を選び、$file ファイルを選択します。';
  }

  @override
  String importGuideOpenSettings(String app) {
    return '$appを開いて設定に移動します。';
  }

  @override
  String importGuideLogIn(String app) {
    return 'パソコンで自分の$appインスタンスにログインします。';
  }

  @override
  String get importGuidePaprikaSubtitle => 'Paprika 3のすべてのレシピを写真付きでインポート';

  @override
  String get importGuidePaprikaStep1 => '端末でPaprika 3を開き、設定または「ファイル」メニューに移動します。';

  @override
  String get importGuidePaprikaStep2Title => 'すべてのレシピをエクスポート';

  @override
  String get importGuidePaprikaStep2 => '「Export」をタップし、「Paprika Export Format」(.paprikarecipes)を選びます。すべてのレシピと写真を含むファイルが作成されます。';

  @override
  String get importGuidePaprikaStep2Tip => 'iOS/Androidでは「設定」>「Export」、パソコンでは「ファイル」>「Export」です。';

  @override
  String get importGuidePaprikaStep4 => 'レシピを確認し、不要なもののチェックを外してから「インポート」をタップします。写真は自動で取り込まれます。';

  @override
  String get importGuideMelaSubtitle => 'レシピ管理アプリMelaからレシピをインポート';

  @override
  String get importGuideMelaStep2 => '「Export」をタップし、すべてのレシピをエクスポートします。.melarecipesファイルが作成されます。';

  @override
  String get importGuideMelaStep2Tip => '個別のレシピを.melarecipeファイルとして共有することもできます。';

  @override
  String get importGuideMelaStep4 => 'レシピを確認してインポートします。カテゴリはタグに変換されます。';

  @override
  String get importGuideCroutonSubtitle => 'Croutonアプリからレシピをインポート';

  @override
  String get importGuideCroutonStep2Title => 'データをエクスポート';

  @override
  String get importGuideCroutonStep2 => '「Export」をタップすると、すべてのレシピを含む.crumbファイルが作成されます。';

  @override
  String get importGuideCroutonStep4 => 'レシピを確認してインポートします。材料のセクションはそのまま残ります。';

  @override
  String get importGuideRecipeKeeperSubtitle => 'Recipe Keeperからインポート（ZIPまたはHTML）';

  @override
  String get importGuideRecipeKeeperStep1 => 'Recipe Keeperを開き、「設定」>「Export」に移動します。';

  @override
  String get importGuideRecipeKeeperStep2 => '「Export as ZIP」または「Export as HTML」を選びます。ZIP形式には写真が含まれます。';

  @override
  String get importGuideRecipeKeeperStep2Tip => 'ZIPでのエクスポートがおすすめです。レシピの写真がすべて含まれます。';

  @override
  String get importGuideRecipeKeeperStep3 => 'Recipe Spellbook を開き、+ をタップして「ファイルを読み込む」を選び、ZIP / HTML ファイルを選択します。';

  @override
  String get importGuideRecipeKeeperStep4 => 'すべてのレシピが自動で検出されます。確認して写真ごとインポートしましょう。';

  @override
  String get importGuideCopyMeThatSubtitle => 'CopyMeThatのHTMLエクスポートからインポート';

  @override
  String get importGuideCopyMeThatStep1 => 'パソコンでCopyMeThat.comにログインします。';

  @override
  String get importGuideCopyMeThatStep2 => '「Settings」>「Export」に移動し、すべてのレシピを含むHTMLファイルをダウンロードします。';

  @override
  String get importGuideCopyMeThatStep4 => 'HTMLファイル内のすべてのレシピが読み込まれ、インポートできる状態になります。';

  @override
  String get importGuideMealieSubtitle => 'セルフホスト型レシピ管理Mealieからインポート';

  @override
  String get importGuideMealieStep2 => '「Admin」>「Backups」で新しいバックアップを作成し、JSONエクスポートをダウンロードします。';

  @override
  String get importGuideMealieStep2Tip => 'レシピのページから個別のレシピをJSONでエクスポートすることもできます。';

  @override
  String get importGuideMealieStep4 => 'Mealieのレシピデータは整理されているので、すべての項目が正確にインポートされます。';

  @override
  String get importGuideTandoorSubtitle => 'Tandoor Recipesからインポート';

  @override
  String get importGuideTandoorStep2 => '「Admin」>「Export」でレシピを選び、JSONでダウンロードします。';

  @override
  String get importGuideTandoorStep4 => 'キーワードと材料の詳細はそのまま残ります。確認してインポートしましょう。';

  @override
  String get importGuideCookmateSubtitle => 'Cookmateの.mcbエクスポートからインポート';

  @override
  String get importGuideCookmateStep1 => 'Cookmate（旧「My CookBook」）を開いて設定に移動します。';

  @override
  String get importGuideCookmateStep2 => '「Export」をタップして.mcb形式を選びます。レシピと写真が含まれます。';

  @override
  String get importGuideCookmateStep4 => 'すべてのレシピがカテゴリと写真ごとインポートされます。';

  @override
  String get importGuidePlanToEatSubtitle => 'Plan to EatのCSVエクスポートからインポート';

  @override
  String get importGuidePlanToEatStep1 => 'パソコンでPlan to Eatのアカウントにログインします。';

  @override
  String get importGuidePlanToEatStep2 => '「Settings」>「Export Data」に移動し、レシピをCSVファイルでダウンロードします。';

  @override
  String get importGuidePlanToEatStep4 => 'タイトル、材料、作り方、タグ、時間など、すべての列が読み込まれます。';

  @override
  String get importGuideMasterCookSubtitle => 'MasterCookの.mxpファイルをインポート';

  @override
  String get importGuideMasterCookStep1 => 'MasterCookを開き、エクスポートするレシピを選びます。';

  @override
  String get importGuideMasterCookStep2 => '「ファイル」>「Export」で.mxp形式を選びます。';

  @override
  String get importGuideMasterCookStep4 => '固定幅のレイアウトは自動で読み込まれます。レシピを確認してインポートしましょう。';

  @override
  String get importGuideMealMasterSubtitle => 'Meal-Masterの.mmfファイルをインポート';

  @override
  String get importGuideMealMasterStep1Title => 'ファイルを探す';

  @override
  String get importGuideMealMasterStep1 => 'パソコン内のMeal-Masterの.mmfまたは.mkファイルを探します。';

  @override
  String get importGuideMealMasterStep2Tip => 'Meal-Masterのファイル1つに数百件のレシピが入っていることもあります。';

  @override
  String get importGuideMealMasterStep3 => 'ファイル内のすべてのレシピが読み込まれます。2列に並んだ材料にも対応しています。';

  @override
  String get importGuideCooklangSubtitle => 'Cooklangの.cookレシピファイルをインポート';

  @override
  String get importGuideCooklangStep1Title => '.cookファイルを探す';

  @override
  String get importGuideCooklangStep1 => 'Cooklangのレシピファイルを探します。拡張子が.cookのプレーンテキストファイルです。';

  @override
  String get importGuideCooklangStep2Tip => 'Cooklangの記法（@材料、#調理器具、~タイマー）は自動で読み込まれます。';

  @override
  String get importGuideCooklangStep3 => '記法から材料が取り出され、手順は読みやすい文章に整えられます。';

  @override
  String get importGuideLivingCookbookSubtitle => 'Living Cookbookの.fdxファイルをインポート';

  @override
  String get importGuideLivingCookbookStep1 => 'Living Cookbookを開き、「ファイル」>「Export」に移動します。';

  @override
  String get importGuideLivingCookbookStep2 => 'FDX（Food Data Exchange）形式を選び、レシピをエクスポートします。';

  @override
  String get importGuideLivingCookbookStep4 => 'XMLデータが、材料と手順のそろったレシピに変換されます。';

  @override
  String get importGuideSamsungFoodSubtitle => 'Samsung FoodのJSONエクスポートからインポート';

  @override
  String get importGuideSamsungFoodStep1Title => 'データをリクエスト';

  @override
  String get importGuideSamsungFoodStep1 => 'Samsung Foodのアプリかウェブサイトを開き、「Settings」>「Privacy」>「Download My Data」に移動します。';

  @override
  String get importGuideSamsungFoodStep2Title => 'エクスポートをダウンロード';

  @override
  String get importGuideSamsungFoodStep2 => 'ダウンロード用のリンクが届きます（時間がかかる場合があります）。JSONファイルをダウンロードします。';

  @override
  String get importGuideSamsungFoodStep2Tip => '以前Whiskを使っていた場合も、形式は同じです。';

  @override
  String get importGuideSamsungFoodStep4 => 'Samsung Foodのレシピデータが読み込まれ、インポートできる状態になります。';

  @override
  String get communityPublishDailyLimitReached => '本日の写真アップロード上限に達しました。明日もう一度お試しください。';

  @override
  String communityPublishPhotosDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'サーバーが$count枚の写真を保存しなかったため、除外されました。次回の更新時に再送信されます。',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreNoFile => 'ファイルが選択されていません。';

  @override
  String get backupRestoreTooLarge => 'このバックアップは展開するとアプリで扱える量を超えるため、何もインポートされませんでした。破損している可能性があります。';

  @override
  String get backupRestoreNothing => 'インポートするものがありません。';

  @override
  String backupRestoreImported(String items) {
    return 'インポートしました: $items';
  }

  @override
  String backupRestoreCookbooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レシピ本$count冊',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'レシピ$count件',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreShoppingLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '買い物リスト$count件',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreMealPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '献立$count件',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'タグ$count件',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '（重複$count件をスキップ）',
    );
    return '$_temp0';
  }

  @override
  String importPreviewOwnExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recipe Spellbookのエクスポート（レシピ$count件）',
    );
    return '$_temp0';
  }

  @override
  String get barcodeNovaUnprocessed => '未加工';

  @override
  String get barcodeNovaProcessedIngredients => '加工された食材';

  @override
  String get barcodeNovaProcessedFood => '加工食品';

  @override
  String get barcodeNovaUltraProcessed => '超加工';

  @override
  String get barcodeScoreUnknown => '不明';

  @override
  String get barcodeNutriScoreExcellent => '非常に良い';

  @override
  String get barcodeNutriScoreGood => '良い';

  @override
  String get barcodeNutriScoreAverage => '普通';

  @override
  String get barcodeNutriScorePoor => 'やや悪い';

  @override
  String get barcodeNutriScoreBad => '悪い';

  @override
  String get barcodeAdditives => '添加物';

  @override
  String barcodeAdditivesFound(int count) {
    return '$count件';
  }

  @override
  String barcodeAdditivesCaution(int count) {
    return '注意 $count件';
  }

  @override
  String barcodeAdditivesModerate(int count) {
    return '中程度 $count件';
  }

  @override
  String get barcodeAdditiveNotInDatabase => 'データベースにありません';

  @override
  String get shoppingSharedCanTick => '共有リスト：アイテムにチェックは付けられますが、追加や削除はできません';

  @override
  String get shoppingSharedViewOnly => '共有リスト：閲覧のみ';

  @override
  String shoppingImportedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のアイテムをインポートしました',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportWrongFile => 'このファイルはRecipe Spellbookの買い物リストのエクスポートではありません。';

  @override
  String get groceryInstacartStores => 'Costco、Publix、Safeway、Aldi、Sprouts ほか1,500以上の店舗';

  @override
  String get groceryKrogerStores => 'Kroger、Fred Meyer、Ralphs、Harris Teeter など';

  @override
  String get webImportBlocked => 'サイトにリクエストをブロックされました。代わりにレシピのテキストをコピーして貼り付けてください。';

  @override
  String get webImportRateLimited => 'サイトが現在リクエストを受け付けていません。1分後にもう一度お試しください。';

  @override
  String webImportSiteError(int code) {
    return 'サイトで現在問題が発生しています（HTTP $code）。しばらくしてからもう一度お試しください。';
  }

  @override
  String webImportHttpError(int code) {
    return 'ページを読み込めませんでした（HTTP $code）。';
  }

  @override
  String webImportNotAWebPage(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pdf': 'レシピが見つかりません。そのリンクはWebページではなくPDFです。',
        'image': 'レシピが見つかりません。そのリンクはWebページではなく画像です。',
        'video': 'レシピが見つかりません。そのリンクはWebページではなく動画です。',
        'audio': 'レシピが見つかりません。そのリンクはWebページではなく音声ファイルです。',
        'zip': 'レシピが見つかりません。そのリンクはWebページではなくZIPファイルです。',
        'other': 'レシピが見つかりません。そのリンクはWebページではなくファイルです。',
      },
    );
    return '$_temp0';
  }

  @override
  String get webImportPageTooLarge => 'レシピが見つかりません。そのページは大きすぎて読み込めません。';

  @override
  String webImportUnreadableEncoding(String charset) {
    return 'そのページはこのアプリで読み込めない文字コード（$charset）を使用しています。';
  }

  @override
  String get webImportNoRecipeInVideo => 'その動画の説明にレシピが見つかりませんでした。';

  @override
  String get webImportTimedOut => 'Webサイトの応答に時間がかかりすぎました。しばらくしてからもう一度お試しください。';

  @override
  String pantryCookOptionalMissing(String items) {
    return 'お好みで：$items';
  }

  @override
  String pantryCookRecipesInCookbookUsing(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$cookbookの$count件のレシピで使えます',
      zero: '$cookbookで使えるレシピはまだありません',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeScreen => 'ホーム画面';

  @override
  String get settingsHomeScreenSubtitle => 'ホームに表示する内容を選択';

  @override
  String get homeSettingsIntro => '使わないものをオフにして、ホームをすっきりさせましょう。あいさつ、検索バー、追加ボタンは常に表示されます。';

  @override
  String get homeSettingsGroupPlanning => '計画';

  @override
  String get homeSettingsGroupTips => 'ヒントとリマインダー';

  @override
  String get homeSectionLibraryChips => 'ライブラリのショートカット';

  @override
  String get homeSectionLibraryChipsDesc => '検索バーの下の「すべてのレシピ」「お気に入り」「レシピ本」';

  @override
  String get homeSectionNextSevenDaysDesc => '今後1週間に予定した食事';

  @override
  String get homeSectionShoppingList => '買い物リスト';

  @override
  String get homeSectionShoppingListDesc => 'まだ買うものの数';

  @override
  String get homeSectionWhatCanIMakeDesc => 'パントリーで作れるレシピの数';

  @override
  String get homeSectionDinnerDesc => '理由つきの夕食のアイデアをいくつか';

  @override
  String get homeSectionJumpBackInDesc => '今日の食事、ピン留めしたレシピ、最近見たレシピ';

  @override
  String get homeSectionFavoritesDesc => 'お気に入りのレシピを一列に';

  @override
  String get homeSectionBrowse => 'コースとカテゴリ';

  @override
  String get homeSectionBrowseDesc => 'コースとカテゴリでレシピ本を見る';

  @override
  String get homeSectionCookbooksDesc => 'レシピ本の棚。タップで切り替え';

  @override
  String get homeSectionCravingDesc => '気分に合うレシピを提案します';

  @override
  String get homeSectionGuides => 'ガイドのヒント';

  @override
  String get homeSectionGuidesDesc => 'はじめての方へ。閉じるまで表示される、使い方ガイドのカード';

  @override
  String get homeSectionBackup => 'バックアップのリマインダー';

  @override
  String get homeSectionBackupDesc => 'クラウド同期がオフで、レシピがバックアップされていないときのお知らせ';

  @override
  String get homeSectionCookbookUpdates => 'レシピ本の更新';

  @override
  String get homeSectionCookbookUpdatesDesc => 'コミュニティのレシピ本に更新があるときのお知らせ';

  @override
  String get homeJumpBackInMeals => '今日予定している食事';

  @override
  String get homeJumpBackInPinned => 'ピン留めしたレシピ';

  @override
  String get homeJumpBackInRecent => '最近見たレシピ';

  @override
  String get homeJumpBackInRecentCount => '最近見たレシピの表示数';

  @override
  String get homeEditHomeScreen => 'ホーム画面を編集';

  @override
  String get homeAllSectionsHidden => 'ホームのセクションはすべてオフになっています。';

  @override
  String get cookbookPdfAction => '印刷またはPDFで保存';

  @override
  String get cookbookPdfSubtitle => '表紙・目次・すべてのレシピをまとめて、印刷や共有ができます';

  @override
  String get cookbookPdfIncludePhotos => '写真を含める';

  @override
  String get cookbookPdfPhotosHint => '写真なしにするとファイルが小さくなり、インクも節約できます。';

  @override
  String get cookbookPdfPageSize => '用紙サイズ';

  @override
  String get cookbookPdfLetter => 'レター';

  @override
  String get cookbookPdfA4 => 'A4';

  @override
  String get cookbookPdfMake => 'PDFを作成';

  @override
  String get cookbookPdfPreparing => 'レシピを準備しています';

  @override
  String cookbookPdfProgress(int current, int total) {
    return '$total件中$current件目のレシピを追加中';
  }

  @override
  String get cookbookPdfFinishing => 'ページをまとめています';

  @override
  String get cookbookPdfReady => 'PDFの準備ができました';

  @override
  String cookbookPdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countページ',
    );
    return '$_temp0';
  }

  @override
  String cookbookPdfLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを追加できませんでした。',
    );
    return '$_temp0';
  }

  @override
  String get cookbookPdfFailed => 'PDFを作成できませんでした。もう一度お試しください。';

  @override
  String get cookbookPdfNoRecipes => 'このレシピ本にはまだレシピがありません。';

  @override
  String get cookbookPdfContents => '目次';

  @override
  String get cookbookPdfOtherRecipes => 'その他のレシピ';

  @override
  String printLabelServes(String servings) {
    return '分量: $servings';
  }

  @override
  String get prepRemindersName => '下ごしらえリマインダー';

  @override
  String get prepRemindersDesc => '献立の前日の夜に、冷凍庫から出すもの、水に浸けるもの、漬け込むものをお知らせします';

  @override
  String get prepReminderTitle => '明日の下ごしらえ';

  @override
  String prepReminderThaw(String items, String recipe) {
    return '$recipe用の$itemsを冷凍庫から出しておきましょう。';
  }

  @override
  String prepReminderSoak(String items, String recipe) {
    return '$recipe用の$itemsを水に浸けておきましょう。';
  }

  @override
  String prepReminderMarinate(String items, String recipe) {
    return '$recipe用の$itemsを漬け込んでおきましょう。';
  }

  @override
  String prepReminderAhead(String recipe) {
    return '$recipeは前もって準備が必要です。今夜レシピを確認しましょう。';
  }

  @override
  String prepReminderItems(String items, String last) {
    return '$itemsと$last';
  }

  @override
  String prepReminderMore(int count) {
    return 'ほか$count件';
  }

  @override
  String get prepReminderTime => '通知の時刻';

  @override
  String get plannerPrepAhead => '前日に下ごしらえ';

  @override
  String get translateRecipe => 'レシピを翻訳';

  @override
  String translateToLanguage(String language) {
    return '$languageに翻訳';
  }

  @override
  String get translatingRecipe => '翻訳中...';

  @override
  String translatedToLanguage(String language) {
    return '$languageに翻訳済み';
  }

  @override
  String get showOriginal => '原文を表示';

  @override
  String get chooseLanguage => '言語を選択';

  @override
  String get saveTranslation => '翻訳を保存';

  @override
  String get saveTranslationConfirmTitle => '翻訳を保存しますか？';

  @override
  String saveTranslationConfirmMessage(String language) {
    return 'ライブラリのレシピが$languageの翻訳に変わります。原文は保存され、いつでも戻せます。';
  }

  @override
  String get translationSaved => '翻訳をレシピに保存しました';

  @override
  String get translationFailed => 'レシピを翻訳できませんでした。接続を確認してもう一度お試しください。';

  @override
  String recipeTimePrep(String time) {
    return '下準備 $time';
  }

  @override
  String recipeTimeCook(String time) {
    return '調理 $time';
  }

  @override
  String get cookingNextStep => '次の手順';

  @override
  String cookingUpNext(String step) {
    return '次: $step';
  }

  @override
  String get homeChangeMeal => '食事を変更';

  @override
  String get homeStartCooking => '調理を始める';

  @override
  String get yesterday => '昨日';

  @override
  String get browseShowEmpty => '空の項目も表示';

  @override
  String get browseHideEmpty => '空の項目を隠す';

  @override
  String get uncategorizedHint => '候補をタップするとレシピを分類できます。';

  @override
  String cookbookOpenNow(String count) {
    return '$count、使用中';
  }

  @override
  String get searchInPantry => '手持ちの食材で';

  @override
  String get addSheetPhoto => 'ページや写真を読み取る';

  @override
  String get addSheetPhotoSub => '印刷でも手書きでも';

  @override
  String get addSheetText => 'レシピの文章を貼り付ける';

  @override
  String get addSheetTextSub => 'メモ、メール、チャットから';

  @override
  String get addSheetFile => 'ファイルを読み込む';

  @override
  String get addSheetFileSub => '別のレシピアプリやバックアップから';

  @override
  String get addSheetWrite => '自分で書く';

  @override
  String get addSheetPaste => '貼り付け';

  @override
  String get editChangePhoto => '写真を変更';

  @override
  String get editChangeCover => '表紙を変更';

  @override
  String get addBarIngredient => '材料';

  @override
  String get addBarStep => '手順';

  @override
  String get stepPhoto => '写真';

  @override
  String get editAllAsText => 'すべてをテキストで編集';

  @override
  String countFollowers(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'フォロワー$countString人',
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
      other: '評価 $rating（$countString人）',
    );
    return '$_temp0';
  }

  @override
  String communityRatedShort(String rating) {
    return '評価 $rating';
  }

  @override
  String communityPublishedTotal(int count, String saves) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '公開中 $countString件、合計 $saves',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishLatest => '最新の変更を公開';

  @override
  String get communityChooseSome => '選んで保存';

  @override
  String communitySaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピをすべて保存',
    );
    return '$_temp0';
  }

  @override
  String get communitySaveToMine => '自分のレシピに保存';

  @override
  String communityPublishStep(int current, int total) {
    return 'ステップ $current/$total。';
  }

  @override
  String get communityPublishPick => '共有するレシピ本を選んでください。';

  @override
  String get communityPublishCheck => '表示内容を確認してください。';

  @override
  String communityReadyToPublish(String recipes) {
    return '$recipes、公開できます';
  }

  @override
  String get communityNeedsMore => 'レシピが足りません';

  @override
  String communityNeedsMoreHint(int count) {
    return 'レシピ本には$count件以上必要です。';
  }

  @override
  String communityAddMore(int count) {
    return 'あと$count件追加';
  }

  @override
  String get communityPublishSnapshot => '今の内容のコピーが共有されます。変更は後から公開できます。';

  @override
  String get settingsGroupLook => '外観と文字';

  @override
  String get settingsGroupLookSub => 'テーマ、文字サイズ、言語';

  @override
  String get settingsGroupRecipesSub => '単位、材料、栄養';

  @override
  String get settingsGroupPlanningSub => '売り場、パントリー、リマインダー';

  @override
  String get settingsGroupLabels => 'タグとカテゴリ';

  @override
  String get settingsGroupLabelsSub => 'レシピの分類方法';

  @override
  String get settingsGroupData => 'バックアップとデータ';

  @override
  String get settingsGroupDataSub => '書き出し、移行、ゴミ箱';

  @override
  String get settingsAllergiesNone => '未設定';

  @override
  String get convertUnitsSub => 'レシピが別の単位系を使っているとき';

  @override
  String get importUpdateTitle => '読み込んで既存のものを更新';

  @override
  String get importUpdateSub => '一致する料理本とレシピを更新し、新しいものを追加します';

  @override
  String get getPremium => 'プレミアムを入手';

  @override
  String get premiumOnceNote => '一度だけのお支払い、サブスクなし';

  @override
  String get premiumPitch => 'プレミアムなら、レシピをすべての端末で同期し、家族と共有できます。';

  @override
  String get trashIntro => '期限が過ぎると、レシピは完全に削除されます。';

  @override
  String get allergyIntro => '避けたいものを選んでください。含まれるレシピに警告が表示されます。';

  @override
  String get allergyCheckLabel => '警告は材料名から判断するため、見落とすことがあります。必ず表示ラベルを確認してください。';

  @override
  String get themeOthers => 'ほかのテーマ';

  @override
  String get themeMakeOwn => '自分のテーマを作る';

  @override
  String get themeMatchDevice => '端末に合わせる';

  @override
  String get moreBringIn => 'レシピを取り込む';

  @override
  String get moreSharingHelp => '共有とヘルプ';

  @override
  String get substitutionsShort => '代用食材';

  @override
  String get aboutWhatsNew => '新機能';

  @override
  String get autoConvertTitle => '単位を自動で変換';

  @override
  String get restoreAPurchase => '購入を復元';

  @override
  String get accountFollowersRow => 'フォロワー';

  @override
  String get premiumHeadline => 'あなたのレシピを、すべてのデバイスで';

  @override
  String premiumPayOnce(String price) {
    return '$priceの一回払い。定期購入はありません。';
  }

  @override
  String get premiumFreeStays => 'レシピの無制限保存は、どちらでも無料のままです。';

  @override
  String get familyHeadline => 'ひとつのキッチンを、みんなのスマホで';

  @override
  String get familyPitch => '最大30人。すべてが常に同じ状態に保たれます。';

  @override
  String get familyPitchCookbooks => '共有のレシピブック';

  @override
  String get familyPitchList => 'ひとつの買い物リスト';

  @override
  String get familyPitchPlan => '同じ献立';

  @override
  String get familyHaveCode => 'コードがある';

  @override
  String get familyStart => 'ファミリーを作る';

  @override
  String get familyOwnerWord => 'オーナー';

  @override
  String get helpSearchHint => '何にお困りですか？';

  @override
  String get helpGetInTouch => 'お問い合わせ';

  @override
  String get helpEmailUs => 'メールを送る';

  @override
  String get helpReportProblem => '問題を報告';

  @override
  String get helpSuggest => '提案する';

  @override
  String get helpSeeAll => 'すべての質問を見る';

  @override
  String get helpImportSocial => 'InstagramやTikTokから取り込む';

  @override
  String get helpMoveDevice => '新しいスマホにレシピを移す';

  @override
  String get transferMoveTitle => '別のデバイスに移す';

  @override
  String get transferOnceNote => 'レシピ、レシピブック、献立を一度だけコピーします。';

  @override
  String get transferThisHas => 'このデバイスにレシピがある';

  @override
  String get transferThisHasSub => 'もう一方のためのコードを表示します';

  @override
  String get transferThisNew => 'これが新しいデバイス';

  @override
  String get transferThisNewSub => 'コードを入力またはスキャン';

  @override
  String get transferThisNewSubTyped => 'もう一方のコードを入力';

  @override
  String get transferStepNote => '常に同じ状態に保ちたい場合は、プレミアム同期をご利用ください。';

  @override
  String get guidesFastest => 'いちばん早い方法';

  @override
  String get guidesFastestBody => 'どこでもレシピを開き、共有をタップしてRecipe Spellbookを選びます。';

  @override
  String get guidesSocial => 'SNSアプリ';

  @override
  String get guidesElse => 'その他';

  @override
  String get isbnScanBack => '裏表紙をスキャン';

  @override
  String get isbnFitFrame => 'バーコードを枠内に合わせてください';

  @override
  String get isbnTypeInstead => '番号を入力する';

  @override
  String get flashLabel => 'ライト';

  @override
  String get nutritionExample => '例：1人分あたり';

  @override
  String get nutritionChartRow => 'グラフ';

  @override
  String get nutritionColorsRow => '色';

  @override
  String get nutritionShownRow => '表示する栄養素';

  @override
  String get nutritionFillTitle => '未入力の栄養情報を補う';

  @override
  String get nutritionFillSub => 'すべてのレシピが対象';

  @override
  String substitutionsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ほか$count件',
    );
    return '$_temp0';
  }

  @override
  String pantryCookNeed(String items) {
    return '足りないもの：$items';
  }

  @override
  String pantryCookNeedMore(String items, int count) {
    return '$items、ほか$count点';
  }

  @override
  String get pantryCookHaveThis => '持っています';

  @override
  String get pantryCookDetails => '必要なものを見る';

  @override
  String get plannerSetTime => '時刻を設定';

  @override
  String get settingsLightOrDark => 'ライト / ダーク';

  @override
  String get recipeTitleMissing => 'まずレシピのタイトルを入力してください';

  @override
  String get servingsFewer => '人数を減らす';

  @override
  String get servingsMore => '人数を増やす';

  @override
  String cookLogSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count回作りました（最後は$date）',
    );
    return '$_temp0';
  }

  @override
  String get cookLogTitle => '調理の記録';

  @override
  String get cookLogNote => 'メモ（任意）';

  @override
  String get cookLogNoteHint => '次は塩を控えめに';

  @override
  String get cookLogFinished => '召し上がれ';

  @override
  String get cookLogFinishedBody => '調理の記録に追加しました。次回のために残しておきたいことはありますか？';

  @override
  String get cookLogAdded => '調理の記録に追加しました';

  @override
  String get cookLogDeleteConfirm => 'この記録を削除しますか？';

  @override
  String cookLogDate(String date) {
    return '作った日: $date';
  }

  @override
  String get morePhotosTitle => 'その他の写真';

  @override
  String morePhotosCount(int count, int max) {
    return '$count / $max';
  }

  @override
  String photoPosition(int current, int total) {
    return '写真 $current / $total';
  }

  @override
  String get videoLinkLabel => '動画のリンク';

  @override
  String get videoLinkInvalid => 'ウェブのリンクではありません';

  @override
  String videoWatch(String site) {
    return '$siteで動画を見る';
  }

  @override
  String get videoOpenFailed => '動画を開けませんでした';

  @override
  String get cookingReturn => '調理に戻る';

  @override
  String cookingSwitchTo(String recipe) {
    return '$recipeに切り替える';
  }

  @override
  String get exactAlarmTitle => 'タイマーを時間どおりに鳴らす';

  @override
  String get exactAlarmBody => 'スマートフォンがスリープ中だと、Androidはタイマーの通知を数分遅らせることがあります。次の画面でRecipe Spellbookの「アラームとリマインダー」を許可すると、時間どおりに通知されます。';

  @override
  String get exactAlarmAllow => '設定を開く';

  @override
  String get cookModeVoiceHint => '聞いています。「次」「戻る」「停止」「タイマー5分」と話してください';

  @override
  String get communitySignInToBlock => 'ブロックするにはサインインしてください';

  @override
  String get communityBlock => 'ブロック';

  @override
  String communityBlockPerson(String name) {
    return '$nameさんをブロック';
  }

  @override
  String communityBlockTitle(String name) {
    return '$nameさんをブロックしますか？';
  }

  @override
  String get communityBlockBody => 'この人のレシピ本とレシピはコミュニティに表示されなくなり、お互いのフォローも解除されます。保存済みのレシピはライブラリに残ります。ブロックはアカウント画面でいつでも解除できます。';

  @override
  String communityBlocked(String name) {
    return '$nameさんをブロックしました';
  }

  @override
  String communityBlockedHereOnly(String name) {
    return '$nameさんをこの端末で非表示にしました。アカウントにはまだ保存できていないため、ほかの端末では引き続き表示されることがあります。';
  }

  @override
  String get communityUnblock => 'ブロックを解除';

  @override
  String communityUnblocked(String name) {
    return '$nameさんのブロックを解除しました';
  }

  @override
  String get communityUnblockFailed => 'ブロックを解除できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String communityYouBlocked(String name) {
    return '$nameさんをブロックしています';
  }

  @override
  String get communityYouBlockedBody => '共有内容をもう一度見るには、ブロックを解除してください。';

  @override
  String get communityReportRecipeTitle => 'このレシピを報告';

  @override
  String get communityReportSentTitle => '報告を送信しました';

  @override
  String communityReportSentBody(String name) {
    return 'ありがとうございます。まもなく確認します。$nameさんをブロックして、共有内容を表示しないようにすることもできます。';
  }

  @override
  String get communityReportNote => 'メモ（任意）';

  @override
  String get communityReportNoteHint => '問題の内容を書いていただくと、早く確認できます。';

  @override
  String get communityReportSend => '報告を送信';

  @override
  String get blockedPeople => 'ブロックした人';

  @override
  String get blockedPeopleIntro => 'これらの人がコミュニティで共有した内容は表示されません。';

  @override
  String get blockedPeopleEmpty => 'ブロックした人はいません。相手のページ、またはコミュニティで共有された内容のメニューからブロックできます。';

  @override
  String get blockedOnThisDevice => '今のところこの端末のみ';

  @override
  String get adminOpenAndReview => '開いて確認';

  @override
  String get adminBan => '利用停止';

  @override
  String get adminWarn => '警告';

  @override
  String adminBanTitle(String name) {
    return '$nameさんを利用停止にしますか？';
  }

  @override
  String get adminBanBody => 'すべての端末からサインアウトされ、再びサインインできなくなります。公開した内容はコミュニティで非表示になります。「対応済みのアカウント報告」から元に戻せます。';

  @override
  String adminWarnTitle(String name) {
    return '$nameさんに警告しますか？';
  }

  @override
  String get adminWarnBody => '警告を記録して報告を完了します。アカウントと公開した内容はそのままです。';

  @override
  String adminBanned(String name) {
    return '$nameさんを利用停止にしました';
  }

  @override
  String adminWarned(String name) {
    return '$nameさんへの警告を記録しました';
  }

  @override
  String get adminUnban => '利用停止を解除';

  @override
  String adminUnbanned(String name) {
    return '$nameさんは再びサインインできます';
  }

  @override
  String get adminUnbanFailed => '利用停止を解除できませんでした。サーバーがまだ対応していない可能性があります。';

  @override
  String get adminHandledReports => '対応済みのアカウント報告';

  @override
  String adminRemoveTitle(String title) {
    return '「$title」を削除しますか？';
  }

  @override
  String get adminRemoveBody => 'コミュニティで誰にも表示されなくなります。すでに保存されたコピーは残ります。';

  @override
  String adminApprovedItem(String title) {
    return '「$title」を公開しました';
  }

  @override
  String adminRemovedItem(String title) {
    return '「$title」を削除しました';
  }

  @override
  String get adminLoadPartFailed => '一部を読み込めませんでした。更新してもう一度お試しください。';

  @override
  String get adminReasonNone => '理由の記載なし';

  @override
  String get adminReasonBadText => '許可されていない可能性のある言葉';

  @override
  String get adminReasonUserReport => 'ユーザーからの報告';

  @override
  String get adminReasonUnscanned => '写真は自動チェックされていません。判断する前に確認してください。';

  @override
  String get communityUpdateUnderReview => '保存しました。変更は審査中で、承認されると表示されます。';

  @override
  String publicationsUpdateAllUnderReview(int count, String titles) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString件が審査中です：$titles',
    );
    return '$_temp0';
  }

  @override
  String get shareLiveExplained => '参加した人には変更がすぐに反映されます。リンクはオフにするまで使えます。';

  @override
  String get shareCopyExplained => '今の状態のコピーです。リンクを知っている人は24時間、開いて保存できます。後からの変更は含まれません。';

  @override
  String get shareNotesHint => 'オフの場合、自分のメモは共有されません。評価が共有されることはありません。';

  @override
  String get shareTurnOff => 'オフにする';

  @override
  String get shareLiveLinkOff => 'リンクをオフにしました。すでに参加している人はそのままです。';

  @override
  String get shareCopyLinkOff => 'リンクは使えなくなりました';

  @override
  String get shareTurnOffFailed => 'リンクをオフにできませんでした。まだ使える状態です。接続を確認してもう一度お試しください。';

  @override
  String get shareStop => '共有を停止';

  @override
  String shareStopTitle(String name) {
    return '「$name」の共有を停止しますか？';
  }

  @override
  String get shareStopBody => '招待リンクが使えなくなり、ほかの人はアクセスできなくなります。自分の端末からは何も削除されません。';

  @override
  String get shareStopFailed => '共有を完全には停止できませんでした。まだアクセスできる人がいる可能性があります。接続を確認してもう一度お試しください。';

  @override
  String shareRemovePersonTitle(String name) {
    return '$nameさんを外しますか？';
  }

  @override
  String get shareRemovePersonBody => 'この人はアクセスできなくなります。戻ってこられないよう、招待リンクも使えなくなります。ほかの人を招待するには新しいリンクを作成してください。';

  @override
  String sharePersonRemoved(String name) {
    return '$nameさんはアクセスできなくなりました';
  }

  @override
  String get shareRemoveFailed => '完全には外せませんでした。接続を確認してもう一度お試しください。';

  @override
  String get sharePermissionFailed => '権限を変更できませんでした。もう一度お試しください。';

  @override
  String get shareLoadFailed => 'アクセスできる人を読み込めませんでした。接続を確認してください。';

  @override
  String shareHoursLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'あと$countString時間使えます',
    );
    return '$_temp0';
  }

  @override
  String get myShareLinks => '共有中のリンク';

  @override
  String get myShareLinksEmpty => '今有効なリンクはありません。共有したリンクはここに表示され、オフにできます。';

  @override
  String get myShareLinksLive => 'ライブリンク';

  @override
  String get myShareLinksCopies => '一時リンク';

  @override
  String get familyLoadFailed => 'ファミリーを読み込めませんでした。接続を確認してもう一度お試しください。';

  @override
  String get familyActionFailed => 'うまくいかず、何も変更されていません。接続を確認してもう一度お試しください。';

  @override
  String familyRemoveEnds(String name) {
    return '$nameさんはファミリーが共有しているレシピ本とリストを使えなくなり、ファミリーも$nameさんのものを使えなくなります。家族のパントリーからも外れます。ファミリーコードが変わるため、戻るには新しい招待が必要です。';
  }

  @override
  String get familyLeaveEnds => 'ファミリーが共有しているレシピ本とリストを使えなくなり、ファミリーもあなたのものを使えなくなります。家族のパントリーからも外れます。自分のレシピは残ります。戻るには招待が必要です。';

  @override
  String get familyDeleteEnds => '全員が外れます。互いに共有しているレシピ本とリスト、家族のパントリーは共有されなくなり、ファミリーコードも使えなくなります。各自のレシピは残ります。この操作は取り消せません。';

  @override
  String get premiumGet => 'プレミアムを購入';

  @override
  String get priceBeforePay => 'お支払いの前に価格が表示されます。';

  @override
  String get priceLoadAgain => '価格を再読み込み';

  @override
  String get purchaseNotAllowed => 'この端末またはストアアカウントでは購入がオフになっています。ストアの設定を確認してください。';

  @override
  String get purchaseUnavailable => '現在ストアでプレミアムを購入できません。後でもう一度お試しください。';

  @override
  String get purchaseOtherAccount => 'この購入は別のRecipe Spellbookアカウントのものです。使うにはそのアカウントでサインインしてください。';

  @override
  String get purchaseBusy => '別の購入を処理中です。少しお待ちください。';

  @override
  String get purchaseDidNotGoThrough => '購入が完了しませんでした。少し待ってもう一度お試しください。';

  @override
  String get filterWithIngredients => 'この食材を使う';

  @override
  String get filterWithoutIngredients => 'この食材を使わない';

  @override
  String get filterAddIngredient => '食材を追加';

  @override
  String get filterMaxTime => '調理時間の上限';

  @override
  String get filterMinRating => '評価の下限';

  @override
  String filterStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '星$countつ以上',
    );
    return '$_temp0';
  }

  @override
  String get filterFavoritesOnly => 'お気に入りのみ';

  @override
  String get filterAllergyFree => 'アレルゲンなし';

  @override
  String get filterSaved => '保存したフィルター';

  @override
  String get filterSave => 'このフィルターを保存';

  @override
  String get filterName => 'フィルター名';

  @override
  String filterDeleted(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get plannerCopyDay => 'この日をコピー';

  @override
  String get plannerCopyWeek => 'この週をコピー';

  @override
  String get plannerCopyTo => 'コピー先';

  @override
  String get plannerCopyWeekTo => 'コピー先の週の日を選択';

  @override
  String plannerMealsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の食事を追加しました',
    );
    return '$_temp0';
  }

  @override
  String get plannerMealsAlreadyThere => '同じ食事がすでに予定されています';

  @override
  String get plannerSaveMenu => 'この週を献立として保存';

  @override
  String get plannerMenus => '保存した献立';

  @override
  String get plannerMenusEmpty => '献立はまだありません。気に入った週を保存すると、いつでもまた使えます。';

  @override
  String get plannerMenuName => '献立の名前';

  @override
  String plannerMenuSaved(String name) {
    return '「$name」を献立に保存しました';
  }

  @override
  String plannerMenuDeleted(String name) {
    return '「$name」を削除しました';
  }

  @override
  String get plannerMenuStart => '献立の開始日';

  @override
  String plannerMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件の食事',
      zero: '食事なし',
    );
    return '$_temp0';
  }

  @override
  String get plannerRepeatWeekly => '毎週くり返す';

  @override
  String get plannerRepeatHowLong => 'あと何週間くり返しますか？';

  @override
  String plannerWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count週間',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutrition => '栄養';

  @override
  String get plannerNutritionPerPerson => '1人分';

  @override
  String plannerNutritionMissing(int missing, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$total件中$missing件は栄養価がないため含まれていません',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutritionNone => '予定したレシピにはまだ栄養価がありません。レシピのページで追加できます。';

  @override
  String get plannerNutritionWeekTotal => '週の合計';

  @override
  String get plannerSendToCalendar => 'カレンダーに送る';

  @override
  String get plannerSendToCalendarHint => 'どのカレンダーアプリでも開けるカレンダーファイル（.ics）を作ります。もう一度送ると同じ予定が更新されます。';

  @override
  String get plannerThisDay => 'この日';

  @override
  String get plannerChooseDates => '期間を選択';

  @override
  String get plannerCalendarSaved => 'カレンダーファイルを保存しました';

  @override
  String get plannerNoMealsInDates => 'この期間に予定した食事はありません';

  @override
  String get sharedChooseCookbookMessage => '共有した内容の保存先となるレシピ本を選んでください。';

  @override
  String get clipPastePrompt => 'このレシピは長いため、ブラウザがコピーしました。「レシピを貼り付け」をタップして取り込んでください。';

  @override
  String get clipPasteAction => 'レシピを貼り付け';

  @override
  String get clipReadPageInstead => '代わりにページを読み込む';

  @override
  String get clipPasteOther => 'クリップボードの内容が変わっています。ブラウザからもう一度レシピを保存するか、ページを読み込んでください。';

  @override
  String get translateSentToGoogle => '翻訳のため、レシピの文章が Google に送信されます。';

  @override
  String get translateIncludeNotes => '自分のメモも含める';

  @override
  String get savedTranslationNote => 'この文章は保存された翻訳です。';

  @override
  String get backToOriginal => '原文に戻す';

  @override
  String get backToOriginalMessage => 'レシピの文章が翻訳前の状態に戻ります。その後に加えた文章の変更は失われます。';

  @override
  String get backToOriginalDone => '原文に戻しました';

  @override
  String get bringRecipesTitle => 'ほかのアプリからレシピを移す';

  @override
  String get bringRecipesQuestion => 'レシピは今どこにありますか？';

  @override
  String get bringRecipesHaveFile => 'ファイルはもうあります';

  @override
  String get bringRecipesOtherDevice => '別の端末の Recipe Spellbook';

  @override
  String get bringRecipesChooseFile => 'ファイルを選ぶ';

  @override
  String get guideCopyLinkTitle => 'リンクをコピー';

  @override
  String get guideCopyLinkDesc => 'ブラウザでレシピを開き、ページのアドレスをコピーします。';

  @override
  String get guidePasteLinkTitle => 'ここに貼り付け';

  @override
  String get guidePasteLinkDesc => 'Recipe Spellbook で + をクリックし、貼り付けをクリックします。';

  @override
  String get guidesFastestBodyDesktop => 'レシピのページのアドレスをコピーし、+ をクリックして貼り付けをクリックします。';

  @override
  String get allergyNothingFound => '登録したアレルゲンは見つかりませんでした。必ずラベルを確認してください。';

  @override
  String get allergyNotChecked => 'このレシピのアレルギーは確認できませんでした。材料とラベルをご自身で確認してください。';

  @override
  String get allergyPartlyChecked => '確認できなかった材料があります。';

  @override
  String barcodeAllergyContains(String allergens) {
    return '含まれるアレルゲン: $allergens';
  }

  @override
  String barcodeAllergyTraces(String allergens) {
    return '微量に含まれる可能性: $allergens';
  }

  @override
  String get barcodeAllergyNone => '登録したアレルゲンの記載はありません。念のためラベルを確認してください。';

  @override
  String get barcodeAllergyUnknown => 'この商品のアレルゲン情報はありません。ラベルを確認してください。';

  @override
  String get shoppingFavoriteAdd => 'お気に入りに追加';

  @override
  String get shoppingFavoriteRemove => 'お気に入りから削除';

  @override
  String get shoppingFavoritesEmpty => 'リストの品目に星を付けると、ここからワンタップで追加できます。';

  @override
  String get shoppingRepeat => '繰り返し';

  @override
  String get shoppingRepeatNever => 'しない';

  @override
  String shoppingRepeatEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count日ごと',
      one: '毎日',
    );
    return '$_temp0';
  }

  @override
  String shoppingRepeatAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '繰り返しの品目を$count件追加しました',
    );
    return '$_temp0';
  }

  @override
  String get shoppingItemNote => 'メモ';

  @override
  String get sessionEndedMessage => '同期を続けるには、もう一度サインインしてください。';

  @override
  String get signOutEverywhere => 'すべての端末からサインアウト';

  @override
  String get signOutEverywhereBody => 'このアカウントを使っているほかのスマートフォン、タブレット、パソコンがすべてサインアウトされます。この端末はサインインしたままです。';

  @override
  String get signOutEverywhereDone => 'ほかの端末をすべてサインアウトしました。';

  @override
  String get signOutEverywhereFailed => 'うまくいきませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get accountSwitchTitle => 'これはどなたのレシピですか？';

  @override
  String accountSwitchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'この端末には別のアカウントのレシピが $count 件あります。',
    );
    return '$_temp0';
  }

  @override
  String get accountSwitchAdd => 'このアカウントにレシピを追加する';

  @override
  String get accountSwitchAddDetail => 'ご自分のレシピに加わり、ほかの端末とも同期されます。';

  @override
  String get accountSwitchSeparate => '別々にしておく';

  @override
  String get accountSwitchSeparateDetail => 'この端末にご自分専用のライブラリができます。何も削除されません。ほかのレシピは、そのアカウントでサインインすると戻ります。';

  @override
  String get syncStatusTitle => '同期の状態';

  @override
  String get syncStatusDetail => 'クラウドに保存済みのものとまだのものを確認できます';

  @override
  String get syncStatusLast => '最後の同期';

  @override
  String get syncStatusNever => 'まだありません';

  @override
  String get syncStatusAllGood => 'すべてクラウドに保存されています。';

  @override
  String get syncStatusOff => 'Cloud Sync はオフです。レシピはこの端末にだけあります。';

  @override
  String syncStatusPhotosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'まだクラウドにない写真が $count 枚あります',
    );
    return '$_temp0';
  }

  @override
  String get syncRefusedTitle => '同期できなかったもの';

  @override
  String get syncRefusedIntro => 'これらは今のところこの端末にだけあります。ほかのものは同期が続いています。';

  @override
  String syncRefusedTooLong(String field) {
    return '長すぎます：$field。短くすると同期されます。';
  }

  @override
  String syncRefusedField(String field) {
    return '問題のある箇所：$field。確認して、レシピをもう一度保存してください。';
  }

  @override
  String get syncRefusedTooLarge => 'このレシピは大きすぎて同期できません。短くするか、2 つに分けてください。';

  @override
  String get syncRefusedOther => 'サーバーがこのレシピを受け付けませんでした。開いて確認し、もう一度保存してください。';

  @override
  String syncRefusedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '買い物の品目や献立など、ほかの $count 件が受け付けられませんでした',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupTitle => '自動バックアップ';

  @override
  String get autoBackupDetail => 'レシピと写真をまるごと自動で保存します';

  @override
  String get autoBackupHowOften => '頻度';

  @override
  String get autoBackupDaily => '毎日';

  @override
  String get autoBackupWeekly => '毎週';

  @override
  String get autoBackupKeep => '残しておくバックアップの数';

  @override
  String get autoBackupFolder => 'フォルダー';

  @override
  String get autoBackupInApp => 'アプリの中';

  @override
  String get autoBackupInAppHint => 'アプリの中のバックアップは、アプリを削除すると失われます。ときどき共有して、別の場所にも保存してください。';

  @override
  String get autoBackupChooseFolder => 'フォルダーを選ぶ';

  @override
  String get autoBackupUseApp => 'アプリの中に保存する';

  @override
  String get autoBackupLast => '最後のバックアップ';

  @override
  String get autoBackupNow => '今すぐバックアップ';

  @override
  String get autoBackupRunning => 'バックアップ中...';

  @override
  String get autoBackupDone => 'バックアップを保存しました。';

  @override
  String get autoBackupFailed => 'バックアップを保存できませんでした。以前のバックアップは残っています。';

  @override
  String get autoBackupNoSpace => 'バックアップの空き容量が足りません。容量を空けて、もう一度お試しください。';

  @override
  String get autoBackupNoFolder => 'このフォルダーには保存できません。別のフォルダーを選んでください。';

  @override
  String get autoBackupList => '保存済みのバックアップ';

  @override
  String get autoBackupRestoreTitle => 'このバックアップを復元しますか？';

  @override
  String get autoBackupRestoreBody => 'ここにないレシピが追加されます。ここにあるほうが新しいレシピはそのままです。何も削除されません。';

  @override
  String get safetyCopiesTitle => '安全コピー';

  @override
  String get safetyCopiesDetail => '更新、復元、リセットの前の状態に戻せます';

  @override
  String get safetyCopiesEmpty => '安全コピーはまだありません。更新、復元、リセットの前にアプリが自動で作り、最新の 3 つを残します。';

  @override
  String get safetyCopyUpgrade => 'アプリの更新前';

  @override
  String get safetyCopyRestore => '復元の前';

  @override
  String get safetyCopyReset => '端末のデータを削除する前';

  @override
  String get safetyCopyGoBack => 'コピーに戻す前';

  @override
  String get safetyCopyUse => '戻す';

  @override
  String get safetyCopyUseTitle => 'このコピーに戻しますか？';

  @override
  String safetyCopyUseBody(String date) {
    return 'レシピが $date の状態に戻ります。今の状態もコピーとして残るので、元に戻せます。';
  }

  @override
  String get safetyCopyUsed => '完了しました。レシピが戻りました。';

  @override
  String get safetyCopyFailed => 'このコピーは使えませんでした。何も変更されていません。';

  @override
  String get trashRecipesHeading => 'レシピ';

  @override
  String trashCookbookDelete(String name) {
    return '「$name」と中のレシピをすべて完全に削除しますか？元に戻せません。';
  }

  @override
  String get resetSaving => '先にすべてをクラウドに保存しています...';

  @override
  String get resetNotSaved => 'すべてをクラウドに保存できませんでした。この端末にだけあるものは失われます。';

  @override
  String restorePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '写真 $count 枚を復元できませんでした。',
    );
    return '$_temp0';
  }

  @override
  String get restoreDiskFull => 'この端末の空き容量が足りないため、何も取り込みませんでした。容量を空けて、もう一度お試しください。';

  @override
  String get restoreAlreadyHere => 'このバックアップの内容はすべて取り込み済みです。';

  @override
  String get errorTryAgainHint => 'もう一度お試しください。';

  @override
  String get errorDeviceFull => 'このデバイスの空き容量が足りません。空きを増やしてからもう一度お試しください。';

  @override
  String get communityPublishTooLarge => 'このレシピ本は写真が多すぎるため公開できません。写真を減らしてもう一度お試しください。';

  @override
  String importRecipesUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このファイルの$count件のレシピを読み取れなかったため、一覧にありません。',
    );
    return '$_temp0';
  }

  @override
  String get aiUntickHint => 'インポートしないものはチェックを外してください。';

  @override
  String aiKeepCount(int count, int total) {
    return '$total件中$count件をインポートします。';
  }

  @override
  String get aiNothingSelected => '何も選択されていません';

  @override
  String get aiHidePrompt => 'プロンプトを隠す';

  @override
  String get aiViewPrompt => 'プロンプトを表示';

  @override
  String aiIncludeRecipe(String title) {
    return '$titleをインポートする';
  }

  @override
  String aiLeaveOutRecipe(String title) {
    return '$titleをインポートしない';
  }

  @override
  String unitsDefaultIs(String system) {
    return '既定: $system';
  }

  @override
  String get unitsDefaultOriginal => '既定: 常に元の表記';

  @override
  String get unitsChangeDefault => '設定で既定を変更';

  @override
  String exampleValue(String example) {
    return '例: $example';
  }

  @override
  String recipesMovedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを「$name」に移動しました',
    );
    return '$_temp0';
  }

  @override
  String recipesCopiedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件のレシピを「$name」にコピーしました',
    );
    return '$_temp0';
  }

  @override
  String get quickAccessSortPriority => '優先度';

  @override
  String get listGenPickAll => 'すべての材料にレシピを選んでください';

  @override
  String listGenTooManyRecipes(int count) {
    return '最初の$count件のレシピだけを使います。リンクされたレシピの一部が含まれないことがあります。';
  }

  @override
  String get listGenLinksTooDeep => 'レシピのリンクが何段も重なっています。一部が含まれないことがあります。';

  @override
  String get storeListTitle => 'Recipe Spellbookの買い物リスト';

  @override
  String storeCreatingList(String store) {
    return '$storeでリストを作成中...';
  }

  @override
  String nutriWarnFiber(int grams) {
    return '食物繊維（$grams g）が多すぎるようです。多くのレシピでは合計5〜30 gです。';
  }

  @override
  String nutriWarnSugar(int sugar, int carbs) {
    return '糖質のうち砂糖（$sugar g）が炭水化物の合計（$carbs g）を超えています。材料の対応を確認してください。';
  }

  @override
  String nutriWarnProtein(int grams) {
    return 'たんぱく質（$grams g）が異常に多くなっています。材料の対応を確認してください。';
  }

  @override
  String nutriWarnCalories(int calories) {
    return 'カロリーがたんぱく質・炭水化物・脂質と合いません。目安は約$calories kcalです。';
  }

  @override
  String nutriWarnFat(int grams) {
    return '脂質（$grams g）が多いようです。バターや油の量を確認してください。';
  }

  @override
  String importedFromSource(String source) {
    return '$sourceからインポート';
  }

  @override
  String get importedFromWeb => 'ウェブからインポート';

  @override
  String get platformWeb => 'ウェブ';

  @override
  String get backupCollecting => 'データを集めています...';

  @override
  String backupDownloadingPhotos(int count) {
    return '$count枚の写真をダウンロード中...';
  }

  @override
  String get backupWriting => 'データを書き込んでいます...';

  @override
  String get backupCompressing => '圧縮しています...';

  @override
  String backupWritingPhotos(int count) {
    return '$count枚の写真を含むバックアップを書き込み中...';
  }

  @override
  String get exportSaveRecipes => 'レシピを保存';

  @override
  String get exportSaveBackup => '完全バックアップを保存';

  @override
  String get exportSubject => 'Recipe Spellbookのエクスポート';

  @override
  String get backupSubject => 'Recipe Spellbookの完全バックアップ';

  @override
  String get importedCookbookName => 'インポートした料理本';

  @override
  String nameImported(String name) {
    return '$name（インポート）';
  }

  @override
  String nameCopy(String name) {
    return '$name（コピー）';
  }

  @override
  String get communityAnonymousChef => '匿名シェフ';

  @override
  String get untitled => '無題';

  @override
  String recipeRestingNote(String time) {
    return '休ませる・冷やす時間: $time';
  }

  @override
  String get shareSomeone => 'だれか';

  @override
  String get cookbookMember => 'メンバー';

  @override
  String guidePictureLabel(String title) {
    return 'スクリーンショット: $title';
  }
}
