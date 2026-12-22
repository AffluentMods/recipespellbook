// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get plannerPrevWeek => 'Semana anterior';

  @override
  String get convertToSection => 'Convertir en sección';

  @override
  String get convertToStep => 'Convertir en paso';

  @override
  String get addSection => 'Añadir sección';

  @override
  String get sectionLabel => 'Sección';

  @override
  String stepsSectionsCount(int steps, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps pasos',
      one: '1 paso',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections secciones',
      one: '1 sección',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get appTitle => 'Recetario Mágico';

  @override
  String get navHome => 'Inicio';

  @override
  String get navCookbooks => 'Recetarios';

  @override
  String get navPlanner => 'Planificador';

  @override
  String get navShopping => 'Compras';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get homeGreeting => '¡Bienvenido de nuevo!';

  @override
  String get homeQuickAccess => 'Acceso Rápido';

  @override
  String get homeMealPlan => 'Comidas de Hoy';

  @override
  String get homePinnedRecipes => 'Recetas Fijadas';

  @override
  String get homeRecentRecipes => 'Vistas Recientemente';

  @override
  String get homeNoMealsPlanned => 'No hay comidas planificadas para hoy';

  @override
  String get homeNoPinnedRecipes => 'Aún no hay recetas fijadas';

  @override
  String get homeNoRecentRecipes => 'No hay recetas recientes';

  @override
  String get recipesTitle => 'Recetas';

  @override
  String get recipesEmpty => 'Aún no hay recetas';

  @override
  String get recipesEmptySubtitle => 'Añade tu primera receta para comenzar';

  @override
  String get recipeAdd => 'Añadir Receta';

  @override
  String get recipeEdit => 'Editar Receta';

  @override
  String get recipeDelete => 'Eliminar Receta';

  @override
  String get recipeDeleteConfirm => '¿Estás seguro de que quieres eliminar esta receta?';

  @override
  String get recipeFavorite => 'Añadir a favoritos';

  @override
  String get recipeUnfavorite => 'Quitar de favoritos';

  @override
  String get recipePin => 'Fijar receta';

  @override
  String get recipeUnpin => 'Desfijar receta';

  @override
  String get recipeShare => 'Compartir receta';

  @override
  String get recipePrint => 'Imprimir receta';

  @override
  String get recipeDuplicate => 'Duplicar receta';

  @override
  String get recipeAddToMealPlan => 'Añadir al plan de comidas';

  @override
  String get recipeAddToShoppingList => 'Añadir a la lista de compras';

  @override
  String get recipeStartCooking => 'Empezar a Cocinar';

  @override
  String get recipeFieldTitle => 'Título';

  @override
  String get recipeFieldDescription => 'Descripción';

  @override
  String get recipeFieldIngredients => 'Ingredientes';

  @override
  String get recipeFieldInstructions => 'Instrucciones';

  @override
  String get recipeFieldNotes => 'Notas';

  @override
  String get notesTitle => 'Notas';

  @override
  String get recipeFieldServings => 'Porciones';

  @override
  String get recipeFieldPrepTime => 'Tiempo de Preparación';

  @override
  String get recipeFieldCookTime => 'Tiempo de Cocción';

  @override
  String get recipeFieldTotalTime => 'Tiempo Total';

  @override
  String get recipeFieldSource => 'Fuente';

  @override
  String get recipeFieldCourse => 'Plato';

  @override
  String get recipeFieldCategory => 'Categoría';

  @override
  String get recipeFieldTags => 'Etiquetas';

  @override
  String get recipeFieldRating => 'Calificación';

  @override
  String get ratingCommon => 'Común';

  @override
  String get ratingUncommon => 'Poco Común';

  @override
  String get ratingRare => 'Raro';

  @override
  String get ratingEpic => 'Épico';

  @override
  String get ratingLegendary => 'Legendario';

  @override
  String get ratingUnrated => 'Sin Calificar';

  @override
  String get minutesAbbrev => 'min';

  @override
  String get hoursAbbrev => 'hr';

  @override
  String get servingsUnit => 'porciones';

  @override
  String get ingredientsTitle => 'Ingredientes';

  @override
  String get ingredientsEmpty => 'Sin ingredientes añadidos';

  @override
  String get ingredientAdd => 'Añadir ingrediente';

  @override
  String get ingredientPlaceholder => 'ej., 2 tazas de harina';

  @override
  String get instructionsTitle => 'Instrucciones';

  @override
  String get instructionsEmpty => 'Sin instrucciones añadidas';

  @override
  String get instructionAdd => 'Añadir paso';

  @override
  String get instructionPlaceholder => 'Describe este paso...';

  @override
  String stepNumber(int number) {
    return 'Paso $number';
  }

  @override
  String get cookbooksTitle => 'Recetarios';

  @override
  String get cookbooksEmpty => 'Aún no hay recetarios';

  @override
  String get cookbookAdd => 'Nuevo Recetario';

  @override
  String get isbnScreenTitle => 'Agregar un recetario por código de barras';

  @override
  String get isbnAddFromBarcode => 'Escanear el código de barras de un recetario';

  @override
  String get isbnAddFromBarcodeSubtitle => 'Agrega un recetario impreso a partir de su ISBN';

  @override
  String get isbnCreateBlank => 'Crear un recetario nuevo';

  @override
  String get isbnCreateBlankSubtitle => 'Empieza una colección vacía';

  @override
  String get isbnPointCamera => 'Apunta la cámara al código de barras de la contraportada';

  @override
  String get isbnTypeLabel => 'ISBN';

  @override
  String get isbnTypeHint => '978-0-00-000000-0';

  @override
  String get isbnTypeHelp => 'O escribe el ISBN impreso sobre el código de barras';

  @override
  String get isbnLookUp => 'Buscar';

  @override
  String get isbnInvalid => 'Eso no parece un ISBN válido. Revisa los 10 o 13 dígitos e inténtalo de nuevo.';

  @override
  String get isbnLookingUp => 'Buscando el libro…';

  @override
  String get isbnNotFound => 'No encontramos este libro en los catálogos. Completa los datos y lo agregaremos de todos modos.';

  @override
  String get isbnTitleLabel => 'Título';

  @override
  String get isbnAuthorLabel => 'Autor';

  @override
  String get isbnAddToLibrary => 'Agregar a mis recetarios';

  @override
  String get isbnScanAnother => 'Escanear otro libro';

  @override
  String get isbnAlreadyAdded => 'Este libro ya está en tus recetarios.';

  @override
  String get isbnOpenCookbook => 'Abrir recetario';

  @override
  String get isbnAddedTitle => 'Agregado a tus recetarios';

  @override
  String get isbnAddedBody => 'Ahora agrega las recetas que cocinas de este libro.';

  @override
  String get isbnAddRecipes => 'Agregar recetas de este libro';

  @override
  String isbnPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'páginas',
      one: 'página',
    );
    return '$count $_temp0';
  }

  @override
  String get isbnScanBookDetected => 'Es el código de barras de un libro. Abriendo el escáner de recetarios.';

  @override
  String get isbnCameraUnavailable => 'Cámara no disponible. Aún puedes escribir el ISBN abajo.';

  @override
  String get bookScanAction => 'Escanear páginas';

  @override
  String get bookScanFromBook => 'Escanear páginas de este libro';

  @override
  String get bookScanIntroTitle => 'Escanear páginas de este libro';

  @override
  String bookScanIntroBody(String book) {
    return 'Fotografía las páginas de recetas una tras otra. Se leen en este dispositivo y cada receta se guarda en $book.';
  }

  @override
  String get bookScanTipLightTitle => 'Página plana, buena luz';

  @override
  String get bookScanTipLightBody => 'Las sombras y las páginas curvadas son más difíciles de leer.';

  @override
  String get bookScanTipOrderTitle => 'Una página tras otra';

  @override
  String get bookScanTipOrderBody => 'Si una receta continúa en la página siguiente, se une automáticamente.';

  @override
  String get bookScanTipPagesTitle => 'Se conservan los números de página';

  @override
  String get bookScanTipPagesBody => 'Cada receta se guarda con la página de la que salió.';

  @override
  String get bookScanStart => 'Empezar a escanear';

  @override
  String get bookScanChoosePhotos => 'O elige fotos';

  @override
  String get bookScanChoosePhotosShort => 'Elegir fotos';

  @override
  String get bookScanTile => 'Páginas de libro';

  @override
  String get bookScanMoreSubtitle => 'Convierte páginas de recetarios impresos en recetas';

  @override
  String get bookScanPrivacy => 'Las páginas se leen en este dispositivo. No se sube nada.';

  @override
  String get bookScanPrivacySynced => 'Las páginas se leen en este dispositivo. Las recetas que agregues se sincronizan con sus fotos.';

  @override
  String get bookScanCameraDenied => 'El acceso a la cámara está desactivado para Recipe Spellbook. Actívalo en Ajustes o elige fotos que ya tomaste.';

  @override
  String get bookScanScannerFailed => 'No se pudo abrir el escáner. Aún puedes elegir fotos que ya tomaste.';

  @override
  String bookScanLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Un escaneo anterior se interrumpió. Sus $count páginas siguen en este dispositivo.',
      one: 'Un escaneo anterior se interrumpió. Su página sigue en este dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String bookScanReadLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leer $count páginas',
      one: 'Leer 1 página',
    );
    return '$_temp0';
  }

  @override
  String get bookScanReadOnly => 'Solo puedes ver este recetario, así que no se le pueden agregar recetas.';

  @override
  String get bookScanReadingTitle => 'Leyendo tus páginas';

  @override
  String bookScanReadingProgress(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get bookScanFindingRecipes => 'Buscando las recetas';

  @override
  String bookScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se encontraron $count recetas',
      one: 'Se encontró 1 receta',
      zero: 'No se encontraron recetas',
    );
    return '$_temp0';
  }

  @override
  String bookScanPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String bookScanPage(String page) {
    return 'pág. $page';
  }

  @override
  String bookScanPages(String pages) {
    return 'págs. $pages';
  }

  @override
  String bookScanSource(String book, String page) {
    return '$book, pág. $page';
  }

  @override
  String bookScanSourcePages(String book, String pages) {
    return '$book, págs. $pages';
  }

  @override
  String get bookScanNoPageNumbers => 'No se encontraron números de página';

  @override
  String get bookScanSetPageNumbers => 'Indicar números de página';

  @override
  String get bookScanChangePageNumbers => 'Números de página';

  @override
  String get bookScanPageNumbersTitle => 'Números de página';

  @override
  String get bookScanFirstPageLabel => 'Primera página';

  @override
  String get bookScanFirstPageHelp => 'El número impreso en la primera página que escaneaste. Las demás siguen en orden.';

  @override
  String bookScanIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredientes',
      one: '1 ingrediente',
      zero: 'Sin ingredientes',
    );
    return '$_temp0';
  }

  @override
  String bookScanStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
      zero: 'Sin pasos',
    );
    return '$_temp0';
  }

  @override
  String get bookScanIssueTitle => 'Falta el título';

  @override
  String get bookScanIssueIngredients => 'No se encontraron ingredientes';

  @override
  String get bookScanIssueSteps => 'No se encontraron pasos';

  @override
  String get bookScanDuplicate => 'Ya está en este libro';

  @override
  String get bookScanUntitled => 'Receta sin título';

  @override
  String get bookScanMergeNext => 'Unir con la siguiente';

  @override
  String get bookScanSplit => 'Dividir en dos';

  @override
  String get bookScanDiscarded => 'Receta descartada';

  @override
  String get bookScanMerged => 'Recetas unidas';

  @override
  String get bookScanSplitHelp => 'Toca la línea donde empieza la segunda receta.';

  @override
  String get bookScanSplitEditedNote => 'Las dos mitades se vuelven a leer de la página, así que se reemplazarán los cambios que hiciste en esta receta.';

  @override
  String get bookScanSplitFailed => 'Esa línea no puede ser el inicio de una segunda receta.';

  @override
  String bookScanAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregar $count recetas',
      one: 'Agregar 1 receta',
    );
    return '$_temp0';
  }

  @override
  String bookScanAdding(int current, int total) {
    return 'Agregando $current de $total';
  }

  @override
  String bookScanAdded(int count, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se agregaron $count recetas a $book',
      one: 'Se agregó 1 receta a $book',
    );
    return '$_temp0';
  }

  @override
  String bookScanAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron agregar $count recetas',
      one: 'No se pudo agregar 1 receta',
    );
    return '$_temp0';
  }

  @override
  String get bookScanChooseCookbookTitle => 'Elige un recetario';

  @override
  String get bookScanChooseCookbook => 'Elige el recetario al que deben ir las recetas escaneadas.';

  @override
  String get bookScanNoCookbook => 'No hay ningún recetario al que se puedan agregar recetas.';

  @override
  String bookScanCookbookGoneChoose(String book) {
    return '$book ya no está en este dispositivo. Elige el recetario al que deben ir estas recetas.';
  }

  @override
  String bookScanCookbookGone(String book) {
    return '$book ya no está en este dispositivo y no hay otro recetario al que agregar estas recetas.';
  }

  @override
  String get bookScanMore => 'Escanear más páginas';

  @override
  String get bookScanEmptyTitle => 'No se encontraron recetas';

  @override
  String get bookScanEmptyBody => 'Las páginas se leyeron, pero ninguna parecía una receta. Inténtalo de nuevo con la página completa en la foto.';

  @override
  String get bookScanNothingReadTitle => 'No se pudo leer nada';

  @override
  String bookScanNothingReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudo leer ninguna de las $count páginas. Inténtalo de nuevo con buena luz y la página completa en la foto.',
      one: 'No se pudo leer la página. Inténtalo de nuevo con buena luz y la página completa en la foto.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanNothingLeftTitle => 'No queda nada por agregar';

  @override
  String get bookScanNothingLeftBody => 'Todas las recetas encontradas se agregaron o se descartaron. Escanea más páginas o vuelve atrás.';

  @override
  String get bookScanTryAgain => 'Escanear de nuevo';

  @override
  String bookScanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count páginas. Escanéalas de nuevo para agregar lo que falta.',
      one: 'No se pudo leer 1 página. Escanéala de nuevo para agregar lo que falta.',
    );
    return '$_temp0';
  }

  @override
  String bookScanUnreadPhotos(int count, String photos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer las fotos $photos. Escanea esas páginas de nuevo para agregar lo que falta.',
      one: 'No se pudo leer la foto $photos. Escanea esa página de nuevo para agregar lo que falta.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanDiscardTitle => '¿Descartar este escaneo?';

  @override
  String bookScanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las $count recetas encontradas no se agregarán.',
      one: 'La receta encontrada no se agregará.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanKeepReviewing => 'Seguir revisando';

  @override
  String get bookScanEditTitle => 'Editar receta';

  @override
  String get bookScanFieldPage => 'Página';

  @override
  String get bookScanFieldSteps => 'Pasos';

  @override
  String get bookScanIngredientsHelp => 'Uno por línea. Termina una línea con dos puntos para convertirla en un encabezado.';

  @override
  String get bookScanStepsHelp => 'Un paso por línea.';

  @override
  String get bookScanViewPage => 'Ver la página';

  @override
  String bookScanPageOf(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get bookScanOptions => 'Más opciones';

  @override
  String get recipeSourceOpen => 'Abrir la fuente';

  @override
  String get cookbookEdit => 'Editar Recetario';

  @override
  String get cookbookDelete => 'Eliminar Recetario';

  @override
  String get cookbookDeleteConfirm => '¿Eliminar este recetario y todas sus recetas?';

  @override
  String cookbookRecipeCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recetas',
      one: '1 receta',
      zero: 'Sin recetas',
    );
    return '$_temp0';
  }

  @override
  String get shoppingDeli => 'Fiambrería';

  @override
  String get shoppingCannedGoods => 'Enlatados y Sopas';

  @override
  String get shoppingCondiments => 'Condimentos y Salsas';

  @override
  String get shoppingGrainsAndPasta => 'Granos, Pasta y Arroz';

  @override
  String get shoppingCookingAndBaking => 'Cocina y Repostería';

  @override
  String get shoppingBreakfastCereal => 'Desayuno y Cereales';

  @override
  String get shoppingBeerWineSpirits => 'Cerveza, Vino y Licores';

  @override
  String get shoppingBaby => 'Bebé';

  @override
  String get shoppingPet => 'Mascotas';

  @override
  String get shoppingHousehold => 'Hogar';

  @override
  String get shoppingPersonalCare => 'Cuidado Personal';

  @override
  String get plannerTitle => 'Planificador de Comidas';

  @override
  String get plannerEmpty => 'No hay comidas planificadas';

  @override
  String get plannerEmptySubtitle => 'Toca + para agregar una comida';

  @override
  String get plannerAddMeal => 'Añadir Comida';

  @override
  String get plannerToday => 'Hoy';

  @override
  String get plannerThisWeek => 'Esta Semana';

  @override
  String get plannerBreakfast => 'Desayuno';

  @override
  String get plannerLunch => 'Almuerzo';

  @override
  String get plannerDinner => 'Cena';

  @override
  String get plannerSnack => 'Merienda';

  @override
  String get shoppingTitle => 'Lista de Compras';

  @override
  String get addFirstItem => 'Añade tu primer artículo';

  @override
  String get addAMeal => 'Añadir una comida';

  @override
  String get clearFilters => 'Borrar filtros';

  @override
  String get shoppingEmpty => 'Tu lista está vacía';

  @override
  String get shoppingEmptySubtitle => 'Añade artículos o importa de recetas';

  @override
  String get shoppingAddItem => 'Añadir artículo...';

  @override
  String get shoppingCheckedItems => 'Artículos Marcados';

  @override
  String get shoppingClearChecked => 'Eliminar marcados';

  @override
  String get shoppingClearAll => 'Eliminar todo';

  @override
  String get shoppingCategories => 'Categorías de Compras';

  @override
  String get shoppingUncategorized => 'Sin categoría';

  @override
  String shoppingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
      zero: 'Sin artículos',
    );
    return '$_temp0';
  }

  @override
  String get shoppingSharedLabel => 'Compartida';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeMode => 'Modo del Tema';

  @override
  String get settingsThemeModeSystem => 'Sistema';

  @override
  String get settingsThemeModeLight => 'Claro';

  @override
  String get settingsThemeModeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsMeasurements => 'Medidas';

  @override
  String get settingsMeasurementsUS => 'EE.UU. (tazas, oz)';

  @override
  String get settingsMeasurementsMetric => 'Métrico (ml, g)';

  @override
  String get settingsKitchenBuddy => 'Kitchen Buddy';

  @override
  String get settingsKitchenBuddySubtitle => 'Un pequeño chef que puedes vestir con monedas';

  @override
  String get settingsRecipes => 'Recetas';

  @override
  String get settingsManageCourses => 'Gestionar Platos';

  @override
  String get settingsManageCategories => 'Gestionar Categorías';

  @override
  String get settingsManageTags => 'Gestionar Etiquetas';

  @override
  String get settingsData => 'Datos';

  @override
  String get settingsExport => 'Exportar Datos';

  @override
  String get settingsExportSubtitle => 'Respaldar tus recetas';

  @override
  String get settingsImport => 'Importar Datos';

  @override
  String get settingsImportSubtitle => 'Restaurar desde respaldo';

  @override
  String get settingsImportFromApps => 'Importar de Otras Apps';

  @override
  String get settingsImportFromAppsSubtitle => 'Paprika, Crouton, Mela y más';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String settingsVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get settingsPrivacy => 'Política de Privacidad';

  @override
  String get settingsTerms => 'Términos de Servicio';

  @override
  String get settingsFeedback => 'Enviar Comentarios';

  @override
  String get importTitle => 'Importar';

  @override
  String get importCreate => 'Crear';

  @override
  String get importCreateSubtitle => 'Escribe tu propia receta';

  @override
  String get importSubtitle => 'Desde URL, imagen o archivo';

  @override
  String get importChooseMethod => '¿Cómo quieres añadir tu receta?';

  @override
  String get importProgress => 'Importando receta...';

  @override
  String get importFromURL => 'Desde URL';

  @override
  String get importFromImage => 'Desde Imagen';

  @override
  String get importFromFile => 'Importar desde archivo';

  @override
  String get importFromText => 'Importar desde Texto';

  @override
  String get importProcessing => 'Procesando...';

  @override
  String get importSuccess => 'Receta importada con éxito';

  @override
  String get importError => 'Error al importar receta';

  @override
  String get importBulkTitle => 'Importar Recetas';

  @override
  String importBulkFound(int count) {
    return 'Se encontraron $count recetas';
  }

  @override
  String get importBulkImportAll => 'Importar Todas';

  @override
  String get importBulkImportFirst => 'Importar Primera';

  @override
  String get searchTitle => 'Buscar';

  @override
  String get searchHint => 'Buscar recetas...';

  @override
  String get searchNoResults => 'No se encontraron recetas';

  @override
  String get searchFilters => 'Filtros';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionAdd => 'Añadir';

  @override
  String get actionDone => 'Hecho';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get actionConfirm => 'Confirmar';

  @override
  String get actionUndo => 'Deshacer';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get actionPaste => 'Pegar';

  @override
  String get actionOk => 'OK';

  @override
  String get actionShare => 'Compartir';

  @override
  String get actionClear => 'Limpiar';

  @override
  String get errorGeneric => 'Algo salió mal';

  @override
  String get errorNetwork => 'Error de red. Por favor verifica tu conexión.';

  @override
  String get errorNotFound => 'No encontrado';

  @override
  String get errorInvalidURL => 'URL inválida';

  @override
  String get successSaved => 'Guardado con éxito';

  @override
  String get successDeleted => 'Eliminado con éxito';

  @override
  String get successCopied => 'Copiado al portapapeles';

  @override
  String get confirmDeleteTitle => 'Confirmar Eliminación';

  @override
  String get confirmDeleteMessage => 'Esta acción no se puede deshacer.';

  @override
  String get emptyStateTitle => 'Nada aquí todavía';

  @override
  String get emptyStateSubtitle => 'Comienza añadiendo tu primer elemento';

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String get dateTomorrow => 'Mañana';

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutos',
      one: 'minuto',
    );
    return '$count $_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'horas',
      one: 'hora',
    );
    return '$count $_temp0';
  }

  @override
  String get trashTitle => 'Papelera';

  @override
  String get trashEmpty => 'La papelera está vacía';

  @override
  String get trashEmptySubtitle => 'Las recetas eliminadas aparecerán aquí durante 30 días';

  @override
  String get trashRestore => 'Restaurar';

  @override
  String get trashRestored => 'restaurada';

  @override
  String get trashDeletePermanently => 'Eliminar permanentemente';

  @override
  String get trashEmptyTrash => 'Vaciar papelera';

  @override
  String get trashEmptyConfirm => 'Esto eliminará permanentemente todas las recetas de la papelera. Esta acción no se puede deshacer.';

  @override
  String get trashEmptied => 'Papelera vaciada';

  @override
  String get trashDeleted => 'Eliminada';

  @override
  String get trashDeletedToday => 'Eliminada hoy';

  @override
  String get trashDeletedYesterday => 'Eliminada ayer';

  @override
  String trashDeletedDaysAgo(int days) {
    return 'Eliminada hace $days días';
  }

  @override
  String get trashExpiresToday => 'Expira hoy';

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'días restantes',
      one: 'día restante',
    );
    return '$days $_temp0';
  }

  @override
  String get cookingModeTitle => 'Modo Cocina';

  @override
  String get cookingSetTimer => 'Poner Temporizador';

  @override
  String get cookingTimerDone => '¡Temporizador Listo!';

  @override
  String get cookingTimerFinished => 'Tu temporizador ha terminado.';

  @override
  String get cookingExitTitle => '¿Salir del Modo Cocina?';

  @override
  String get cookingExitMessage => 'Tu progreso se perderá.';

  @override
  String get cookingExit => 'Salir';

  @override
  String get cookingFinish => 'Finalizar';

  @override
  String get taxonomyAddCourse => 'Añadir Plato';

  @override
  String get taxonomyEditCourse => 'Editar Plato';

  @override
  String get taxonomyDeleteCourse => '¿Eliminar Plato?';

  @override
  String get taxonomyAddCategory => 'Añadir Categoría';

  @override
  String get taxonomyEditCategory => 'Editar Categoría';

  @override
  String get taxonomyDeleteCategory => '¿Eliminar Categoría?';

  @override
  String get taxonomyBuiltIn => 'Predeterminado';

  @override
  String get taxonomyCustom => 'Personalizado';

  @override
  String get taxonomyRestoreDefaults => 'Restaurar Predeterminados';

  @override
  String get taxonomyDefaultsRestored => 'Elementos personalizados eliminados, predeterminados restaurados';

  @override
  String get taxonomyCourseName => 'Nombre del Plato';

  @override
  String get taxonomyCourseNameHint => 'ej. Brunch, Aperitivo';

  @override
  String get taxonomyCategoryName => 'Nombre de Categoría';

  @override
  String get taxonomyCategoryNameHint => 'ej. Sin Gluten, Bajo en Carbohidratos';

  @override
  String get taxonomyEmojiHint => 'Toca el campo de emoji para cambiarlo';

  @override
  String taxonomyDeleteCourseMessage(String name) {
    return '¿Eliminar \"$name\"? Las recetas con este plato quedarán sin categoría.';
  }

  @override
  String taxonomyDeleteCategoryMessage(String name) {
    return '¿Eliminar \"$name\"? Las recetas con esta categoría quedarán sin categoría.';
  }

  @override
  String get settingsQuickAccess => 'Acceso Rápido';

  @override
  String get settingsPlaceholders => 'Imágenes de Marcador';

  @override
  String get actionView => 'Ver';

  @override
  String get browseViewAll => 'Ver Todas las Recetas';

  @override
  String browseRecipesTotal(int count) {
    return '$count recetas en total';
  }

  @override
  String get browseCourses => 'Platos';

  @override
  String get browseCategories => 'Categorías';

  @override
  String get browseNoCourse => 'Sin Plato';

  @override
  String get browseUncategorized => 'Sin Categoría';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get favoritesEmpty => 'Aún no hay recetas favoritas';

  @override
  String get favoritesEmptySubtitle => 'Toca la estrella en cualquier receta para añadirla aquí';

  @override
  String get favoritesRemoved => 'Eliminada de favoritos';

  @override
  String get recentTitle => 'Vistas Recientemente';

  @override
  String get recentEmpty => 'No hay recetas vistas recientemente';

  @override
  String get recentEmptySubtitle => 'Las recetas que veas aparecerán aquí';

  @override
  String get recentJustNow => 'Ahora mismo';

  @override
  String recentMinutesAgo(int count) {
    return 'Hace $count min';
  }

  @override
  String recentHoursAgo(int count) {
    return 'Hace $count horas';
  }

  @override
  String get recentYesterday => 'Ayer';

  @override
  String recentDaysAgo(int count) {
    return 'Hace $count días';
  }

  @override
  String get importFromUrl => 'Importar desde URL';

  @override
  String get importUrlHint => 'URL de la Receta';

  @override
  String get importUrlPlaceholder => 'https://ejemplo.com/receta';

  @override
  String get importFetch => 'Obtener Receta';

  @override
  String get importFetching => 'Obteniendo...';

  @override
  String get importPreview => 'Vista Previa';

  @override
  String get importRecipeFound => '¡Receta encontrada!';

  @override
  String get importReviewSave => 'Revisar y Guardar';

  @override
  String get importEditBeforeSave => 'Puedes editar la receta antes de guardar';

  @override
  String get importSupportedSites => 'Sitios Compatibles';

  @override
  String get importSupportedSitesInfo => 'Funciona con la mayoría de sitios de recetas incluyendo AllRecipes, Food Network, Tasty, BBC Good Food, Epicurious, ¡y muchos más!';

  @override
  String get importFromScan => 'Escanear Receta';

  @override
  String get importFromPdf => 'Importar desde PDF';

  @override
  String get cookbookNew => 'Nuevo Recetario';

  @override
  String get cookbookNameLabel => 'Nombre del Recetario';

  @override
  String get cookbookNameHint => 'ej., Favoritos de la Familia';

  @override
  String get cookbookDescLabel => 'Descripción';

  @override
  String get cookbookDescHint => 'Una colección de recetas...';

  @override
  String get cookbookAddCover => 'Añadir Portada';

  @override
  String get cookbookTapToAdd => 'Toca para añadir imagen de portada';

  @override
  String get cookbookDeleteTitle => '¿Eliminar Recetario?';

  @override
  String cookbookDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'moverán',
      one: 'moverá',
    );
    return 'Este recetario contiene $count $_temp0. Se $_temp1 a la papelera.';
  }

  @override
  String get cookbookCannotDelete => 'No puedes eliminar tu único recetario';

  @override
  String get fontSizeTitle => 'Tamaño del Texto';

  @override
  String get fontSizeReset => 'Restablecer';

  @override
  String get fontSizeSmaller => 'Texto más pequeño';

  @override
  String get fontSizeLarger => 'Texto más grande';

  @override
  String get defaultCookbookName => 'Mis Recetas';

  @override
  String get defaultCookbookDescription => 'Tu colección personal de recetas';

  @override
  String get defaultShoppingListName => 'Lista de Compras';

  @override
  String get courseBreakfast => 'Desayuno';

  @override
  String get courseLunch => 'Almuerzo';

  @override
  String get courseDinner => 'Cena';

  @override
  String get courseAppetizer => 'Aperitivo';

  @override
  String get courseSoup => 'Sopa';

  @override
  String get courseSalad => 'Ensalada';

  @override
  String get courseMain => 'Plato Principal';

  @override
  String get courseSide => 'Acompañamiento';

  @override
  String get courseDessert => 'Postre';

  @override
  String get courseSnack => 'Merienda';

  @override
  String get courseBeverage => 'Bebida';

  @override
  String get categoryQuick => 'Rápido y Fácil';

  @override
  String get categoryHealthy => 'Saludable';

  @override
  String get categoryComfort => 'Comida Reconfortante';

  @override
  String get categoryVegetarian => 'Vegetariano';

  @override
  String get categoryVegan => 'Vegano';

  @override
  String get categoryGlutenFree => 'Sin Gluten';

  @override
  String get categoryDairyFree => 'Sin Lácteos';

  @override
  String get categoryLowCarb => 'Bajo en Carbohidratos';

  @override
  String get categorySpicy => 'Picante';

  @override
  String get categoryFamilyFriendly => 'Para Toda la Familia';

  @override
  String get categoryParty => 'Fiesta';

  @override
  String get categoryHoliday => 'Festivo';

  @override
  String get categoryBbq => 'Parrilla';

  @override
  String get categoryBaking => 'Repostería';

  @override
  String get shoppingProduce => 'Frutas y Verduras';

  @override
  String get shoppingDairy => 'Lácteos y Huevos';

  @override
  String get shoppingMeat => 'Carnes y Aves';

  @override
  String get shoppingSeafood => 'Mariscos';

  @override
  String get shoppingBakery => 'Panadería';

  @override
  String get shoppingFrozen => 'Congelados';

  @override
  String get shoppingPantry => 'Despensa';

  @override
  String get shoppingSpices => 'Especias y Condimentos';

  @override
  String get shoppingBeverages => 'Bebidas';

  @override
  String get shoppingSnacks => 'Snacks';

  @override
  String get shoppingInternational => 'Internacional';

  @override
  String get shoppingOther => 'Otros';

  @override
  String get unitCup => 'taza';

  @override
  String get unitCups => 'tazas';

  @override
  String get unitTablespoon => 'cucharada';

  @override
  String get unitTablespoonAbbrev => 'cda';

  @override
  String get unitTeaspoon => 'cucharadita';

  @override
  String get unitTeaspoonAbbrev => 'cdta';

  @override
  String get unitFluidOunce => 'onza líquida';

  @override
  String get unitFluidOunceAbbrev => 'oz líq';

  @override
  String get unitPint => 'pinta';

  @override
  String get unitQuart => 'cuarto';

  @override
  String get unitGallon => 'galón';

  @override
  String get unitMilliliter => 'mililitro';

  @override
  String get unitMilliliterAbbrev => 'ml';

  @override
  String get unitLiter => 'litro';

  @override
  String get unitLiterAbbrev => 'L';

  @override
  String get unitOunce => 'onza';

  @override
  String get unitOunceAbbrev => 'oz';

  @override
  String get unitPound => 'libra';

  @override
  String get unitPoundAbbrev => 'lb';

  @override
  String get unitGram => 'gramo';

  @override
  String get unitGramAbbrev => 'g';

  @override
  String get unitKilogram => 'kilogramo';

  @override
  String get unitKilogramAbbrev => 'kg';

  @override
  String get unitPinch => 'pizca';

  @override
  String get unitDash => 'chorrito';

  @override
  String get unitClove => 'diente';

  @override
  String get unitCloves => 'dientes';

  @override
  String get unitHead => 'cabeza';

  @override
  String get unitBunch => 'manojo';

  @override
  String get unitCan => 'lata';

  @override
  String get unitPackage => 'paquete';

  @override
  String get unitSlice => 'rebanada';

  @override
  String get unitSlices => 'rebanadas';

  @override
  String get unitPiece => 'pieza';

  @override
  String get unitPieces => 'piezas';

  @override
  String get unitWhole => 'entero';

  @override
  String get unitLarge => 'grande';

  @override
  String get unitMedium => 'mediano';

  @override
  String get unitSmall => 'pequeño';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitInch => 'pulgada';

  @override
  String get unitInches => 'pulgadas';

  @override
  String get unitInchAbbrev => 'pulg';

  @override
  String get unitCentimeter => 'centímetro';

  @override
  String get unitCentimeterAbbrev => 'cm';

  @override
  String get unitMillimeter => 'milímetro';

  @override
  String get unitMillimeterAbbrev => 'mm';

  @override
  String get convertUnitsTitle => 'Convertir unidades';

  @override
  String get convertMetricToImperial => 'Métrico → Imperial';

  @override
  String get convertMetricToImperialDesc => 'ml → fl oz, g → oz, kg → lb';

  @override
  String get convertImperialToMetric => 'Imperial → Métrico';

  @override
  String get convertImperialToMetricDesc => 'tazas → ml, oz → g, cdta → ml';

  @override
  String get convertResetToOriginal => 'Restablecer original';

  @override
  String get settingsRecipeLayout => 'Diseño de Receta';

  @override
  String get settingsRecipeLayoutDescription => 'Elige cómo se muestran los ingredientes e instrucciones';

  @override
  String get settingsRecipeDisplay => 'Visualización de Recetas';

  @override
  String get layoutStacked => 'Apilado';

  @override
  String get layoutStackedDescription => 'Muestra todo el contenido en una lista desplazable';

  @override
  String get layoutTabbed => 'Pestañas';

  @override
  String get layoutTabbedDescription => 'Desliza entre ingredientes e instrucciones';

  @override
  String get recipeSwipeHint => 'Desliza para cambiar de sección';

  @override
  String get recipeIngredients => 'Ingredientes';

  @override
  String get recipeInstructions => 'Instrucciones';

  @override
  String get dateNextWeek => 'La próxima semana';

  @override
  String get timeJustNow => 'Ahora mismo';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count minutos',
      one: 'Hace 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count horas',
      one: 'Hace 1 hora',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count días',
      one: 'Hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count semanas',
      one: 'Hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count meses',
      one: 'Hace 1 mes',
    );
    return '$_temp0';
  }

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count años',
      one: 'Hace 1 año',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return 'en $_temp0';
  }

  @override
  String timeInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return 'en $_temp0';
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
      other: '$count h',
      one: '1 h',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String countRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas',
      one: '1 receta',
      zero: 'Sin recetas',
    );
    return '$_temp0';
  }

  @override
  String countIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredientes',
      one: '1 ingrediente',
      zero: 'Sin ingredientes',
    );
    return '$_temp0';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
      zero: 'Sin pasos',
    );
    return '$_temp0';
  }

  @override
  String countItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos',
      one: '1 artículo',
      zero: 'Sin artículos',
    );
    return '$_temp0';
  }

  @override
  String countSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'seleccionados',
      one: 'seleccionado',
    );
    return '$count $_temp0';
  }

  @override
  String get errorGenericTitle => 'Error';

  @override
  String get errorGenericMessage => 'Algo salió mal. Por favor intenta de nuevo.';

  @override
  String get errorNetworkTitle => 'Error de Conexión';

  @override
  String get errorNetworkMessage => 'Por favor verifica tu conexión a internet e intenta de nuevo.';

  @override
  String get errorNotFoundTitle => 'No Encontrado';

  @override
  String get errorNotFoundMessage => 'El contenido solicitado no pudo ser encontrado.';

  @override
  String get errorInvalidUrlTitle => 'URL Inválida';

  @override
  String get errorInvalidUrlMessage => 'Por favor ingresa una URL válida que comience con http:// o https://';

  @override
  String get errorPermissionDenied => 'Permiso denegado';

  @override
  String get errorStorageFull => 'Almacenamiento lleno';

  @override
  String get errorFileNotFound => 'Archivo no encontrado';

  @override
  String get errorUnsupportedFormat => 'Formato de archivo no soportado';

  @override
  String get errorParsingFailed => 'Error al analizar el contenido';

  @override
  String get errorSaveFailed => 'Error al guardar';

  @override
  String get errorLoadFailed => 'Error al cargar';

  @override
  String get errorDeleteFailed => 'Error al eliminar';

  @override
  String get errorImportFailed => 'Error al importar';

  @override
  String get errorExportFailed => 'Error al exportar';

  @override
  String get errorCameraAccess => 'No se puede acceder a la cámara';

  @override
  String get errorGalleryAccess => 'No se puede acceder a la galería';

  @override
  String get errorTimeout => 'La solicitud expiró';

  @override
  String get errorServerError => 'Error del servidor. Por favor intenta más tarde.';

  @override
  String get errorNoRecipeFound => 'No se encontraron datos de receta en esta página';

  @override
  String get errorInvalidRecipe => 'Datos de receta inválidos';

  @override
  String get errorDuplicateRecipe => 'Esta receta ya existe';

  @override
  String get validationRequired => 'Este campo es requerido';

  @override
  String validationTooShort(int min) {
    return 'Debe tener al menos $min caracteres';
  }

  @override
  String validationTooLong(int max) {
    return 'Debe tener menos de $max caracteres';
  }

  @override
  String get validationInvalidEmail => 'Por favor ingresa un correo válido';

  @override
  String get validationInvalidUrl => 'Por favor ingresa una URL válida';

  @override
  String get validationInvalidNumber => 'Por favor ingresa un número válido';

  @override
  String validationMinValue(int min) {
    return 'Debe ser al menos $min';
  }

  @override
  String validationMaxValue(int max) {
    return 'Debe ser máximo $max';
  }

  @override
  String get photoTakePhoto => 'Tomar Foto';

  @override
  String get photoChooseFromGallery => 'Elegir de la Galería';

  @override
  String get photoRemoveImage => 'Eliminar Imagen';

  @override
  String get shareAsText => 'Texto';

  @override
  String get shareAsImage => 'Imagen';

  @override
  String get shareAsFile => 'Compartir como Archivo';

  @override
  String get shareQrCode => 'Código QR de Receta';

  @override
  String get languageSystem => 'Predeterminado del Sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get scalingOriginal => 'Original';

  @override
  String get scalingHalf => 'Mitad';

  @override
  String get scalingDouble => 'Doble';

  @override
  String get scalingTriple => 'Triple';

  @override
  String get scalingCustom => 'Personalizado';

  @override
  String scalingServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porciones',
      one: '1 porción',
    );
    return '$_temp0';
  }

  @override
  String get importRecipe => 'Importar Receta';

  @override
  String get importFile => 'Archivo';

  @override
  String get importImage => 'Imagen';

  @override
  String get importPaste => 'Pegar';

  @override
  String get importPasteUrl => 'Pegar URL de receta';

  @override
  String get importOr => 'O';

  @override
  String get importSupportsFormats => 'Soporta exportaciones de Paprika, Mela, JSON, ZIP';

  @override
  String get importFromSocialMedia => 'Importa tus recetas de redes sociales o sitios web.';

  @override
  String get tagsTitle => 'Etiquetas';

  @override
  String get tagsSelect => 'Seleccionar Etiquetas';

  @override
  String get tagsNoTags => 'Sin etiquetas todavía';

  @override
  String get tagsCreate => 'Crear Etiqueta';

  @override
  String get tagsCreateNew => 'Crear nueva etiqueta';

  @override
  String get tagsEnterName => 'Ingresa nombre de etiqueta';

  @override
  String get tagsSearch => 'Buscar etiquetas...';

  @override
  String get tagsSuggested => 'Etiquetas Sugeridas';

  @override
  String get tagsRecent => 'Usadas Recientemente';

  @override
  String get tagsAll => 'Todas las Etiquetas';

  @override
  String get tagVegetarian => 'Vegetariano';

  @override
  String get tagVegan => 'Vegano';

  @override
  String get tagGlutenFree => 'Sin Gluten';

  @override
  String get tagDairyFree => 'Sin Lácteos';

  @override
  String get tagNutFree => 'Sin Nueces';

  @override
  String get tagLowCarb => 'Bajo en Carbohidratos';

  @override
  String get tagKeto => 'Keto';

  @override
  String get tagPaleo => 'Paleo';

  @override
  String get tagWhole30 => 'Whole30';

  @override
  String get tagQuick => 'Rápido';

  @override
  String get tagEasy => 'Fácil';

  @override
  String get tagHealthy => 'Saludable';

  @override
  String get tagComfortFood => 'Comida Reconfortante';

  @override
  String get tagFamilyFriendly => 'Para Familia';

  @override
  String get tagKidFriendly => 'Para Niños';

  @override
  String get tagMealPrep => 'Preparación de Comidas';

  @override
  String get tagOnePot => 'Una Olla';

  @override
  String get tagInstantPot => 'Instant Pot';

  @override
  String get tagSlowCooker => 'Olla Lenta';

  @override
  String get tagAirFryer => 'Freidora de Aire';

  @override
  String get tagGrill => 'Parrilla';

  @override
  String get tagBBQ => 'BBQ';

  @override
  String get tagHoliday => 'Festivo';

  @override
  String get tagParty => 'Fiesta';

  @override
  String get tagBudget => 'Económico';

  @override
  String get tagSpicy => 'Picante';

  @override
  String get tagSweet => 'Dulce';

  @override
  String get tagSavory => 'Salado';

  @override
  String get tagLight => 'Ligero';

  @override
  String get tagHearty => 'Contundente';

  @override
  String get tagSummer => 'Verano';

  @override
  String get tagWinter => 'Invierno';

  @override
  String get tagFall => 'Otoño';

  @override
  String get tagSpring => 'Primavera';

  @override
  String get settingsImagePlaceholders => 'Marcadores de Imagen';

  @override
  String get settingsImagePlaceholdersSubtitle => 'Elige qué se muestra cuando faltan imágenes';

  @override
  String get settingsQuickAccessSubtitle => 'Configura lo que aparece en Acceso Rápido';

  @override
  String get settingsManageCoursesSubtitle => 'Agregar, editar o eliminar platos';

  @override
  String get settingsManageCategoriesSubtitle => 'Agregar, editar o eliminar categorías';

  @override
  String get settingsShoppingCategories => 'Categorías de Compras';

  @override
  String get settingsShoppingCategoriesSubtitle => 'Organizar artículos por pasillo';

  @override
  String get shoppingIngredientMappings => 'Mapeo de Ingredientes';

  @override
  String shoppingPriority(int priority) {
    return 'Prioridad: $priority';
  }

  @override
  String get shoppingAddCategory => 'Agregar Categoría';

  @override
  String get shoppingEditCategory => 'Editar Categoría';

  @override
  String get shoppingDeleteCategory => '¿Eliminar Categoría?';

  @override
  String shoppingDeleteCategoryMessage(String name) {
    return '¿Eliminar \"$name\"? Los artículos en esta categoría quedarán sin categoría.';
  }

  @override
  String get shoppingCategoryName => 'Nombre';

  @override
  String get shoppingSearchIngredients => 'Buscar ingredientes...';

  @override
  String shoppingMappingsInfo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'asignaciones',
      one: 'asignación',
    );
    return 'Toca la categoría para cambiar dónde va un ingrediente. ($count $_temp0)';
  }

  @override
  String shoppingCategoryFor(String ingredient) {
    return 'Categoría para \"$ingredient\"';
  }

  @override
  String shoppingMovedTo(String ingredient, String category) {
    return '\"$ingredient\" movido a $category';
  }

  @override
  String shoppingResetToDefault(String ingredient) {
    return '\"$ingredient\" restablecido a predeterminado';
  }

  @override
  String get actionReset => 'Restablecer';

  @override
  String shoppingMappingMoved(String ingredient, String category) {
    return '\"$ingredient\" movido a $category';
  }

  @override
  String shoppingMappingReset(String ingredient) {
    return '\"$ingredient\" restablecido a predeterminado';
  }

  @override
  String get addPhoto => 'Agregar Foto';

  @override
  String get addPhotoSubtitle => 'Toca para seleccionar de galería o cámara';

  @override
  String get viewAllRecipes => 'Ver Todas las Recetas';

  @override
  String recipesTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '$count $_temp0 en total';
  }

  @override
  String get coursesTitle => 'Platos';

  @override
  String get categoriesTitle => 'Categorías';

  @override
  String get courseBrunch => 'Brunch';

  @override
  String get courseMainDish => 'Plato Principal';

  @override
  String get courseSideDish => 'Acompañamiento';

  @override
  String get courseSauce => 'Salsa';

  @override
  String get courseBread => 'Pan';

  @override
  String get categoryBean => 'Frijol';

  @override
  String get categoryBread => 'Pan';

  @override
  String get categoryBurritoTaco => 'Burrito/Taco';

  @override
  String get categoryCasserole => 'Cacerola';

  @override
  String get categoryChickenSteakMeat => 'Pollo/Bistec/Carne';

  @override
  String get categoryDessert => 'Postre';

  @override
  String get categoryFish => 'Pescado';

  @override
  String get categoryFruit => 'Fruta';

  @override
  String get categoryPasta => 'Pasta';

  @override
  String get categoryPizza => 'Pizza';

  @override
  String get categoryPork => 'Cerdo';

  @override
  String get categoryRice => 'Arroz';

  @override
  String get categorySandwich => 'Sándwich';

  @override
  String get categorySeafood => 'Mariscos';

  @override
  String get categorySoup => 'Sopa';

  @override
  String get categoryVegetable => 'Vegetal';

  @override
  String get or => 'o';

  @override
  String get and => 'y';

  @override
  String get wordOf => 'de';

  @override
  String get items => 'artículos';

  @override
  String get more => 'más';

  @override
  String get moreLabel => 'Más';

  @override
  String get less => 'menos';

  @override
  String get all => 'Todo';

  @override
  String get none => 'Ninguno';

  @override
  String get other => 'Otro';

  @override
  String get custom => 'Personalizado';

  @override
  String get defaultValue => 'Predeterminado';

  @override
  String get required => 'Requerido';

  @override
  String get optional => 'Opcional';

  @override
  String get photoChooseGallery => 'Elegir de Galería';

  @override
  String get importFirstRecipe => 'Importar Primera';

  @override
  String get importAllRecipes => 'Importar Todas';

  @override
  String get parseRecipe => 'Analizar Receta';

  @override
  String get shareRecipe => 'Compartir Receta';

  @override
  String get shareExport => 'Exportar';

  @override
  String shareServings(int count) {
    return 'Porciones: $count';
  }

  @override
  String sharePrep(int minutes) {
    return 'Preparación: $minutes min';
  }

  @override
  String shareCook(int minutes) {
    return 'Cocción: $minutes min';
  }

  @override
  String get shareFromApp => 'Compartido desde Recipe Spellbook ✨';

  @override
  String get shareCreatingCard => 'Creando tarjeta de receta...';

  @override
  String shareCheckRecipe(String title) {
    return 'Mira esta receta: $title';
  }

  @override
  String shareErrorImage(String error) {
    return 'Error al crear imagen: $error';
  }

  @override
  String get editItem => 'Editar Artículo';

  @override
  String get selectAll => 'Seleccionar Todo';

  @override
  String get selectNone => 'Seleccionar Ninguno';

  @override
  String get viewPlanner => 'Ver Planificador';

  @override
  String get planNow => 'Planificar Ahora';

  @override
  String get loadingText => 'Cargando...';

  @override
  String get errorText => 'Error';

  @override
  String get errorLoadingMeals => 'Error al cargar comidas';

  @override
  String get readingImage => 'Leyendo imagen...';

  @override
  String get parsingRecipe => 'Analizando receta...';

  @override
  String get noTextInImage => 'No se encontró texto en la imagen';

  @override
  String failedProcessImage(String error) {
    return 'Error al procesar imagen: $error';
  }

  @override
  String get cookingModeExit => 'Salir del Modo Cocina';

  @override
  String cookingModeStep(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get cookingModePrevious => 'Anterior';

  @override
  String get cookingModeNext => 'Siguiente';

  @override
  String get cookingModeFinish => 'Finalizar';

  @override
  String get cookingModeCompleted => '¡Receta Completada!';

  @override
  String get cookingModeGreatJob => '¡Buen trabajo! Disfruta tu comida.';

  @override
  String get mealPlanBreakfast => 'Desayuno';

  @override
  String get mealPlanLunch => 'Almuerzo';

  @override
  String get mealPlanDinner => 'Cena';

  @override
  String get mealPlanSnack => 'Merienda';

  @override
  String get mealPlanAddMeal => 'Agregar Comida';

  @override
  String get mealPlanRemove => 'Quitar del Plan';

  @override
  String get mealPlanNoMeals => 'No hay comidas planificadas';

  @override
  String get mealPlanTapToAdd => 'Toca + para agregar una comida';

  @override
  String get thisWeek => 'Esta Semana';

  @override
  String get itemName => 'Nombre del artículo';

  @override
  String get addToShoppingList => 'Agregar a Lista de Compras';

  @override
  String get addToList => 'Agregar a lista';

  @override
  String addedItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos agregados',
      one: 'artículo agregado',
    );
    return '$count $_temp0 a la lista';
  }

  @override
  String get scanToImport => 'Escanear para importar receta';

  @override
  String xOfY(int current, int total) {
    return '$current de $total';
  }

  @override
  String addItems(int count) {
    return 'Agregar $count Artículos';
  }

  @override
  String failedToParse(String error) {
    return 'Error al analizar: $error';
  }

  @override
  String failedToImport(String error) {
    return 'Error al importar: $error';
  }

  @override
  String get groupBy => 'Agrupar por';

  @override
  String get cookbookHint => 'Toca para seleccionar • Mantén presionado para editar';

  @override
  String get rename => 'Renombrar';

  @override
  String get renameCookbook => 'Renombrar Recetario';

  @override
  String get seeAll => 'Ver todo';

  @override
  String get imagePlaceholders => 'Marcadores de Imagen';

  @override
  String get imagePlaceholdersSubtitle => 'Elige qué se muestra cuando faltan imágenes';

  @override
  String get homeScreenSection => 'Pantalla de Inicio';

  @override
  String get quickAccessSubtitle => 'Configura qué aparece en Acceso Rápido';

  @override
  String get manageCoursesSubtitle => 'Agregar, editar o eliminar platos';

  @override
  String get manageCategoriesSubtitle => 'Agregar, editar o eliminar categorías';

  @override
  String get shoppingCategoriesSubtitle => 'Organizar artículos por pasillo';

  @override
  String get syncSection => 'Sincronización';

  @override
  String get cloudSync => 'Sincronización en la Nube';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get resetApp => 'Restablecer App';

  @override
  String get resetAppSubtitle => 'Eliminar todos los datos permanentemente';

  @override
  String get trashSubtitle => 'Recetas eliminadas (retención de 30 días)';

  @override
  String get importRecipeTitle => 'Importar Receta';

  @override
  String get importSocialMedia => 'Importa tus recetas desde cualquier red social o sitio web.';

  @override
  String get pasteRecipeUrl => 'Pegar URL de receta';

  @override
  String get orDivider => 'O';

  @override
  String get fileOption => 'Archivo';

  @override
  String get imageOption => 'Imagen';

  @override
  String get pasteOption => 'Pegar';

  @override
  String get supportedFormats => 'Soporta exportaciones de Paprika, Mela, JSON, ZIP';

  @override
  String get pasteRecipeTitle => 'Pegar Receta';

  @override
  String get pasteRecipeHint => 'Pega tu receta aquí...';

  @override
  String get quickAccessHelpIntro => 'Estas insignias indican por qué las recetas aparecen aquí:';

  @override
  String get quickAccessHelpMealPlan => 'Programado para hoy';

  @override
  String get quickAccessHelpPinned => 'Has fijado esta receta';

  @override
  String get quickAccessHelpRecent => 'Visto recientemente';

  @override
  String get openCalendar => 'Abrir calendario';

  @override
  String get editNotes => 'Editar notas';

  @override
  String get addNotesHint => 'Agregar notas...';

  @override
  String get moveToAnotherDay => 'Mover a otro día';

  @override
  String get addToPlan => 'Agregar al Plan';

  @override
  String importBulkQuestion(int count) {
    return '¿Quieres importar las $count recetas o seleccionar individualmente?';
  }

  @override
  String get importingRecipes => 'Importando recetas...';

  @override
  String importedRecipesCount(int count) {
    return '$count recetas importadas';
  }

  @override
  String get extractingArchive => 'Extrayendo archivo...';

  @override
  String get themeSpellbook => 'Libro de Hechizos';

  @override
  String get themeForest => 'Bosque';

  @override
  String get themeOcean => 'Océano';

  @override
  String get themeSunset => 'Atardecer';

  @override
  String get themeMidnight => 'Medianoche';

  @override
  String get themeRose => 'Rosa';

  @override
  String get colorTheme => 'Tema de Color';

  @override
  String get colorThemeSubtitle => 'Elige la paleta de colores de tu app';

  @override
  String get preview => 'Vista Previa';

  @override
  String get previewPrimary => 'Primario';

  @override
  String get previewSecondary => 'Secundario';

  @override
  String get previewTertiary => 'Terciario';

  @override
  String get previewError => 'Error';

  @override
  String get placeholderDescription => 'Elige qué mostrar cuando las recetas o recetarios no tienen imágenes.';

  @override
  String get recipePlaceholders => 'Marcadores de Recetas';

  @override
  String get cookbookPlaceholders => 'Marcadores de Recetarios';

  @override
  String get defaultImages => 'Imágenes Predeterminadas';

  @override
  String get defaultImagesDescription => 'Ilustraciones predeterminadas de la app para recetas y recetarios';

  @override
  String get themeBased => 'Basado en Tema';

  @override
  String get themeBasedDescription => 'Degradado con logo basado en tu tema de color';

  @override
  String get groupBySection => 'Por Sección';

  @override
  String get groupByRecipe => 'Por Receta';

  @override
  String get groupByUngrouped => 'Sin Agrupar';

  @override
  String get copyAsText => 'Copiar como Texto';

  @override
  String get printList => 'Imprimir Lista';

  @override
  String get manageLists => 'Gestionar Listas';

  @override
  String get newList => 'Nueva';

  @override
  String get newShoppingList => 'Nueva Lista de Compras';

  @override
  String get listNameHint => 'Nombre de la lista';

  @override
  String get recipeLayoutSetting => 'Diseño de Receta';

  @override
  String get recipeLayoutSettingSubtitle => 'Elige cómo se muestran los detalles de la receta';

  @override
  String get layoutTabbedOption => 'Vista con Pestañas';

  @override
  String get layoutStackedOption => 'Vista Apilada';

  @override
  String get nutrientsTitle => 'Nutrición';

  @override
  String get nutrientsSubtitle => 'Información nutricional por porción';

  @override
  String get addNutrients => 'Agregar Info Nutricional';

  @override
  String get calculateNutrients => 'Calcular desde Ingredientes';

  @override
  String get nutrientsDisclaimer => 'Los valores nutricionales son estimaciones. La precisión depende de las mediciones de ingredientes. Usar una báscula de cocina con mediciones en gramos proporciona la mejor precisión.';

  @override
  String get calories => 'Calorías';

  @override
  String get protein => 'Proteína';

  @override
  String get carbohydrates => 'Carbohidratos';

  @override
  String get fat => 'Grasa';

  @override
  String get fiber => 'Fibra';

  @override
  String get sugar => 'Azúcar';

  @override
  String get sodium => 'Sodio';

  @override
  String get cholesterol => 'Colesterol';

  @override
  String get saturatedFat => 'Grasa Saturada';

  @override
  String get transFat => 'Grasa Trans';

  @override
  String get servingSize => 'Tamaño de Porción';

  @override
  String get perServing => 'Por Porción';

  @override
  String get calculatingNutrients => 'Calculando nutrición...';

  @override
  String get nutrientsCalculated => 'Nutrición calculada';

  @override
  String nutrientsFailed(String error) {
    return 'No se pudo calcular la nutrición: $error';
  }

  @override
  String get premiumFeature => 'Función Premium';

  @override
  String get exportCurrentCookbook => 'Exportar Recetario Actual';

  @override
  String get exporting => 'Exportando...';

  @override
  String get exportAllCookbooks => 'Exportar Todos los Recetarios';

  @override
  String get importing => 'Importando...';

  @override
  String get importFromJson => 'Importar desde JSON';

  @override
  String get importFromJsonSubtitle => 'Selecciona un archivo de respaldo';

  @override
  String get aboutDescription => 'Tu compañero mágico de recetas para organizar, planificar y cocinar comidas deliciosas.';

  @override
  String get madeWithLove => 'Hecho con ❤️ para cocineros caseros en todas partes';

  @override
  String get resetAppWarning => 'Esto eliminará permanentemente todas tus recetas, planes de comidas, listas de compras y configuraciones. Esto no se puede deshacer.';

  @override
  String get actionContinue => 'Continuar';

  @override
  String get finalConfirmation => 'Confirmación Final';

  @override
  String get typeDeleteToConfirm => 'Escribe ELIMINAR para confirmar';

  @override
  String get typeDeleteHint => 'ELIMINAR';

  @override
  String get resetScopeLocal => 'datos locales';

  @override
  String get resetScopeCloud => 'datos en la nube';

  @override
  String get resetScopeAll => 'todos los datos, la sincronización en la nube y tu cuenta';

  @override
  String get resetEverything => 'Restablecer Todo';

  @override
  String get resettingApp => 'Restableciendo app...';

  @override
  String get appResetSuccess => 'App restablecida exitosamente';

  @override
  String get resetFailed => 'Error al restablecer';

  @override
  String get successAdded => 'Agregado exitosamente';

  @override
  String get selectToday => 'Seleccionar Hoy';

  @override
  String get selectTomorrow => 'Seleccionar Mañana';

  @override
  String get addedManually => 'Añadido manualmente';

  @override
  String get unknownRecipe => 'Receta desconocida';

  @override
  String get shoppingListEmpty => 'Tu lista de compras está vacía';

  @override
  String get shoppingListEmptyHint => 'Añade artículos o importa desde recetas';

  @override
  String get settingsKitchenBuddyActive => '¡Tu Kitchen Buddy está listo para cocinar!';

  @override
  String get shoppingCheckAll => 'Marcar todo';

  @override
  String get shoppingUncheckAll => 'Desmarcar todo';

  @override
  String get shoppingManageLists => 'Gestionar listas';

  @override
  String get shoppingNewList => 'Nueva lista de compras';

  @override
  String get shoppingListName => 'Nombre de lista';

  @override
  String get shoppingLists => 'Listas de compras';

  @override
  String get shoppingRenameList => 'Renombrar lista';

  @override
  String get shoppingDeleteList => '¿Eliminar lista?';

  @override
  String get categoryProduce => 'Frutas y verduras';

  @override
  String get categoryDairy => 'Lácteos';

  @override
  String get categoryMeat => 'Carnes';

  @override
  String get categoryBakery => 'Panadería';

  @override
  String get categoryFrozen => 'Congelados';

  @override
  String get categoryBeverages => 'Bebidas';

  @override
  String get categoryPantry => 'Despensa';

  @override
  String get categorySpices => 'Especias';

  @override
  String get categoryInternational => 'Internacional';

  @override
  String get categorySnacks => 'Snacks';

  @override
  String get categoryOther => 'Otros';

  @override
  String get from => 'de';

  @override
  String get deleted => 'eliminado';

  @override
  String get currently => 'Actualmente en';

  @override
  String get autoDetect => 'Detectar automáticamente';

  @override
  String get category => 'Categoría';

  @override
  String get actionNew => 'Nuevo';

  @override
  String get actionCreate => 'Crear';

  @override
  String get tagsAdd => 'Añadir etiqueta';

  @override
  String get tagsSearchOrCreate => 'Buscar o crear etiqueta...';

  @override
  String get tagsNoResults => 'No se encontraron etiquetas';

  @override
  String get color => 'Color';

  @override
  String get icon => 'Icono';

  @override
  String get nutritionTitle => 'Nutrición';

  @override
  String get nutritionEmpty => 'Sin datos nutricionales';

  @override
  String get nutritionEmptyHint => 'Edita esta receta y calcula la nutrición de los ingredientes';

  @override
  String get scaled => 'escalado';

  @override
  String get nutritionCalculate => 'Calcular Nutrición';

  @override
  String get nutritionCalculating => 'Calculando nutrición...';

  @override
  String get nutritionMatchingIngredients => 'Emparejando ingredientes con la base de datos USDA';

  @override
  String get nutritionCalculationFailed => 'No se pudo calcular la nutrición';

  @override
  String get nutritionDisclaimer => 'Los valores nutricionales son estimaciones basadas en datos del USDA. Los valores reales pueden variar según los productos específicos, métodos de preparación y tamaños de porción.';

  @override
  String get nutritionPerServing => 'Por Porción';

  @override
  String nutritionServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porciones',
      one: 'porción',
    );
    return '$count $_temp0';
  }

  @override
  String get nutritionIngredientBreakdown => 'Desglose de Ingredientes';

  @override
  String get nutritionIngredientsMatched => 'Ingredientes Emparejados';

  @override
  String nutritionMatchedCount(int matched, int total) {
    return '$matched de $total ingredientes coincidentes';
  }

  @override
  String nutritionUncertainCount(int count) {
    return '$count necesitan revisión';
  }

  @override
  String get nutritionUncertain => 'verificar coincidencia';

  @override
  String get nutritionNotFound => 'Sin coincidencias. Toca para buscar';

  @override
  String get nutritionRecalculate => 'Recalcular';

  @override
  String get nutritionOverwriteTitle => '¿Sobrescribir datos nutricionales?';

  @override
  String get nutritionOverwriteMessage => 'Esta receta ya tiene datos nutricionales. ¿Deseas recalcular y reemplazarlos con nuevos valores?';

  @override
  String get nutritionCalculated => 'Nutrición calculada con éxito';

  @override
  String get nutritionSave => 'Guardar Nutrición';

  @override
  String get nutritionSelectFood => 'Seleccionar Alimento USDA';

  @override
  String get nutritionSearchFood => 'Buscar alimentos...';

  @override
  String get nutritionNoResults => 'Sin resultados';

  @override
  String get nutritionCalories => 'Calorías';

  @override
  String get nutritionProtein => 'Proteína';

  @override
  String get nutritionCarbs => 'Carbohidratos';

  @override
  String get nutritionFat => 'Grasa Total';

  @override
  String get nutritionSaturatedFat => 'Grasa Saturada';

  @override
  String get nutritionTransFat => 'Grasa Trans';

  @override
  String get nutritionFiber => 'Fibra Dietética';

  @override
  String get nutritionSugar => 'Azúcares';

  @override
  String get nutritionCholesterol => 'Colesterol';

  @override
  String get nutritionSodium => 'Sodio';

  @override
  String get nutritionPotassium => 'Potasio';

  @override
  String get nutritionCalcium => 'Calcio';

  @override
  String get nutritionIron => 'Hierro';

  @override
  String get nutritionVitaminA => 'Vitamina A';

  @override
  String get nutritionVitaminC => 'Vitamina C';

  @override
  String get nutritionVitaminD => 'Vitamina D';

  @override
  String get layoutInfoText => 'Nährwertdaten (falls berechnet) werden in beiden Layouts angezeigt. Das Tab-Layout ermöglicht das Wischen zwischen Abschnitten.';

  @override
  String get settingsManageTagsSubtitle => 'Crear y organizar etiquetas de recetas';

  @override
  String get nutritionTotal => 'Total';

  @override
  String get nutritionAutoCalculate => 'Calcular automáticamente';

  @override
  String get nutritionManualEntry => 'Ingresar manualmente';

  @override
  String get nutritionManualEntryTitle => 'Ingresar valores conocidos';

  @override
  String get nutritionManualEntryDescription => 'Si conoce los valores nutricionales exactos (del empaque, sitio web, etc.), ingréselos aquí.';

  @override
  String get nutritionMainNutrients => 'Nutrientes principales';

  @override
  String get nutritionOtherNutrients => 'Otros nutrientes';

  @override
  String get nutritionEnterAtLeastOne => 'Ingrese al menos calorías o un macronutriente';

  @override
  String get nutritionHowToFix => 'Cómo corregir';

  @override
  String get nutritionHowToImproveAccuracy => 'Cómo mejorar la precisión';

  @override
  String get nutritionEditIngredient => 'Editar ingrediente';

  @override
  String get nutritionSearchUsda => 'Buscar en USDA';

  @override
  String get nutritionEnterManually => 'Ingresar manualmente';

  @override
  String get nutritionManualIngredientHint => 'Ingrese los valores nutricionales para esta cantidad de ingrediente. Verifique la etiqueta del paquete o una base de datos de nutrición.';

  @override
  String get nutritionApplyManual => 'Aplicar valores manuales';

  @override
  String get nutritionTotalRecipe => 'Nutrición total de la receta';

  @override
  String get nutritionMatchRate => 'Tasa de coincidencia';

  @override
  String get allergySettingsTitle => 'Configuración de alergias';

  @override
  String get allergyInfoText => 'Seleccione sus alérgenos a continuación. Recipe Spellbook le advertirá cuando las recetas contengan ingredientes a los que es alérgico.';

  @override
  String allergySelectedCount(int count) {
    return '$count alérgenos seleccionados';
  }

  @override
  String get allergySelectAll => 'Seleccionar todo';

  @override
  String get allergyClearAll => 'Borrar todo';

  @override
  String get allergyMajorTitle => 'Alérgenos principales';

  @override
  String get allergyMajorSubtitle => 'Alérgenos alimentarios principales reconocidos por la FDA';

  @override
  String get allergyAdditionalTitle => 'Alérgenos adicionales';

  @override
  String get allergyAdditionalSubtitle => 'Otras sensibilidades alimentarias comunes';

  @override
  String get allergyWillWarn => 'Se le advertirá sobre este alérgeno';

  @override
  String get allergyWarningTitle => '⚠️ Advertencia de alergia';

  @override
  String get allergyWarningTitlePossible => '⚠️ Posibles alérgenos';

  @override
  String get allergyContains => 'Contiene:';

  @override
  String get allergyMayContain => 'Puede contener:';

  @override
  String get allergyContainsAllergens => 'Contiene alérgenos';

  @override
  String get allergyManageSettings => 'Administrar configuración de alergias';

  @override
  String get allergyDetailsTitle => 'Detalles del alérgeno';

  @override
  String get settingsAllergies => 'Alergias';

  @override
  String get settingsAllergiesSubtitle => 'Configurar advertencias de alérgenos';

  @override
  String get allergenMilk => 'Leche/Lácteos';

  @override
  String get allergenEggs => 'Huevos';

  @override
  String get allergenFish => 'Pescado';

  @override
  String get allergenShellfish => 'Mariscos';

  @override
  String get allergenTreeNuts => 'Frutos secos';

  @override
  String get allergenPeanuts => 'Cacahuetes';

  @override
  String get allergenWheat => 'Trigo/Gluten';

  @override
  String get allergenSoy => 'Soja';

  @override
  String get allergenSesame => 'Sésamo';

  @override
  String get allergenMustard => 'Mostaza';

  @override
  String get allergenCelery => 'Apio';

  @override
  String get allergenLupin => 'Lupino';

  @override
  String get allergenMollusks => 'Moluscos';

  @override
  String get allergenSulfites => 'Sulfitos';

  @override
  String get allergenCorn => 'Maíz';

  @override
  String get allergenNightshades => 'Solanáceas';

  @override
  String get nutritionCopyFromAuto => 'Copiar del cálculo automático';

  @override
  String get nutritionEstimatedDisclaimer => 'Los valores son estimaciones basadas en datos del USDA';

  @override
  String get actionDiscard => 'Descartar';

  @override
  String get unsavedChangesTitle => 'Cambios sin guardar';

  @override
  String get unsavedChangesMessage => 'Tienes cambios sin guardar. ¿Deseas guardarlos?';

  @override
  String get tagsEmptyTitle => 'Sin etiquetas todavía';

  @override
  String get tagsEmptySubtitle => 'Crea etiquetas para organizar tus recetas por necesidades dietéticas, tipo de comida y más.';

  @override
  String get tagsLoadDefaults => 'Cargar etiquetas predeterminadas';

  @override
  String get tagsAddNew => 'Agregar etiqueta';

  @override
  String get tagsEdit => 'Editar etiqueta';

  @override
  String get tagsDelete => 'Eliminar etiqueta';

  @override
  String tagsDeleteConfirm(String name) {
    return '¿Estás seguro de que deseas eliminar \"$name\"?';
  }

  @override
  String get tagsNameLabel => 'Nombre de etiqueta';

  @override
  String get tagsIconLabel => 'Icono (emoji)';

  @override
  String get tagsColorLabel => 'Color';

  @override
  String get settingsKitchenBuddyEnabled => '¡Gana monedas y viste a tu compañero!';

  @override
  String get settingsRecipeLayoutSubtitle => 'Personalizar cómo se muestran las recetas';

  @override
  String get shareLink => 'Enlace';

  @override
  String get shareDocument => 'Documento';

  @override
  String get sharePrint => 'Imprimir';

  @override
  String get shareLinkDescription => 'Comparte un enlace para que otros puedan ver esta receta.';

  @override
  String get shareLinkNote => 'Los destinatarios necesitan la app Recipe Spellbook o pueden ver en la web.';

  @override
  String get shareCreatingDocument => 'Creando documento...';

  @override
  String get editLayoutTitle => 'Diseño de edición';

  @override
  String get editLayoutStacked => 'Apilado';

  @override
  String get editLayoutTabbed => 'Pestañas';

  @override
  String get editLayoutStackedDesc => 'Todas las secciones en una vista desplazable';

  @override
  String get editLayoutTabbedDesc => 'Pestañas separadas para detalles, ingredientes, instrucciones';

  @override
  String get tabDetails => 'Detalles';

  @override
  String get tabIngredients => 'Ingredientes';

  @override
  String get tabInstructions => 'Instrucciones';

  @override
  String get stepImageAdd => 'Añadir imagen';

  @override
  String get stepImageChange => 'Cambiar imagen';

  @override
  String get stepImageRemove => 'Eliminar imagen';

  @override
  String get stepTimer => 'Temporizador';

  @override
  String stepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get recipeAddToCookbook => 'Añadir a libro de cocina';

  @override
  String get recipeMoveToTrash => 'Mover a papelera';

  @override
  String get tagsEmpty => 'Sin etiquetas';

  @override
  String get nutritionPerServingLabel => 'Por porción';

  @override
  String get nutritionTotalLabel => 'Receta completa';

  @override
  String get trendingRecipes => 'Recetas populares';

  @override
  String get addShortcut => 'Agregar acceso directo de Recipe Spellbook';

  @override
  String get addShortcutSubtitle => 'Importa recetas con un toque';

  @override
  String get importGuides => 'Lee nuestras guías de importación';

  @override
  String get useOnDesktop => 'Usar Recipe Spellbook en el escritorio';

  @override
  String get inviteFriends => 'Invitar amigos';

  @override
  String get inviteFriendsTitle => 'Compartir Recipe Spellbook';

  @override
  String get inviteFriendsSubtitle => '¡Invita a tus amigos y familiares a cocinar juntos!';

  @override
  String get shareApp => 'Compartir App';

  @override
  String get maybeLater => 'Quizás después';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get upgradeToPremium => 'Mejorar a Premium';

  @override
  String get premiumSubtitle => 'Desbloquea sincronización, recetas ilimitadas y más';

  @override
  String get leaderboards => 'Clasificaciones';

  @override
  String get achievements => 'Logros';

  @override
  String get cookingStats => 'Estadísticas de cocina';

  @override
  String get stepByStepGuides => 'Guías paso a paso';

  @override
  String get importGuidesSubtitle => 'Aprende cómo importar recetas de tus apps y sitios web favoritos';

  @override
  String get importFromOtherApps => 'Importar desde otras apps';

  @override
  String get orderOnline => 'Pedir en línea';

  @override
  String get helpTitle => 'Ayuda';

  @override
  String get navMenu => 'Menú';

  @override
  String get mealPlanTitle => 'Mi Plan de Comidas';

  @override
  String get noRecipesYet => 'Sin recetas aún';

  @override
  String get breakfast => 'Desayuno';

  @override
  String get lunch => 'Almuerzo';

  @override
  String get dinner => 'Cena';

  @override
  String get snack => 'Merienda';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenChocolate => 'Chocolate y Cacao';

  @override
  String get allergenCaffeine => 'Cafeína';

  @override
  String get allergenAlcohol => 'Alcohol';

  @override
  String get allergenCitrus => 'Cítricos';

  @override
  String get allergenStoneFruits => 'Frutas de Hueso';

  @override
  String get allergenCoconut => 'Coco';

  @override
  String get allergenGarlic => 'Ajo';

  @override
  String get allergenOnion => 'Cebolla';

  @override
  String get allergenMushrooms => 'Champiñones';

  @override
  String get allergenAvocado => 'Aguacate';

  @override
  String get allergenBanana => 'Plátano';

  @override
  String get allergenKiwi => 'Kiwi';

  @override
  String get allergenLatexFoods => 'Reactivos al Látex';

  @override
  String get allergenFodmap => 'Alto en FODMAP';

  @override
  String get allergenHistamine => 'Alto en Histamina';

  @override
  String get allergenSalicylates => 'Salicilatos';

  @override
  String get allergenMsg => 'Glutamato Monosódico';

  @override
  String get allergenRedMeat => 'Carne Roja (Alfa-gal)';

  @override
  String get allergenGelatin => 'Gelatina';

  @override
  String get allergyWarningContains => 'Puede contener:';

  @override
  String get allergyDismissForRecipe => 'Descartar para esta receta';

  @override
  String get allergyDismissUndo => 'Deshacer';

  @override
  String get allergyWarningDismissed => 'Advertencia descartada para esta receta';

  @override
  String get scaleCustom => 'Personalizado';

  @override
  String get scaleCustomTitle => 'Escala Personalizada';

  @override
  String get scaleCustomHint => 'Ingresa cualquier número (ej. 0.75 para ¾, 2.5 para 2½)';

  @override
  String get scaleApply => 'Aplicar';

  @override
  String get addStep => 'Agregar paso';

  @override
  String get noInstructionsYet => 'Sin instrucciones aún';

  @override
  String get addFirstStep => 'Agregar primer paso';

  @override
  String get enterInstruction => 'Ingresa la instrucción...';

  @override
  String get addStepImage => 'Agregar imagen al paso';

  @override
  String get removeStep => 'Eliminar paso';

  @override
  String get plannerNoMeals => 'Sin comidas planificadas';

  @override
  String get plannerAddMealHint => 'Toca + para agregar una comida para este día';

  @override
  String plannerMealAdded(String recipe, String mealType) {
    return '$recipe agregada a $mealType';
  }

  @override
  String get plannerShareMealPlan => 'Compartir plan de comidas';

  @override
  String get plannerAddWeekToShopping => 'Agregar semana a lista de compras';

  @override
  String get plannerClearWeek => 'Limpiar esta semana';

  @override
  String get plannerClearWeekConfirm => 'Esto eliminará todas las comidas planificadas para esta semana. No se puede deshacer.';

  @override
  String get plannerWeekCleared => 'Semana limpiada';

  @override
  String get plannerGoToToday => 'Ir a hoy';

  @override
  String get plannerAddAnother => 'Agregar otra comida';

  @override
  String get plannerSearchRecipes => 'Buscar recetas...';

  @override
  String get mealTypeBreakfast => 'Desayuno';

  @override
  String get mealTypeLunch => 'Almuerzo';

  @override
  String get mealTypeDinner => 'Cena';

  @override
  String get mealTypeSnack => 'Merienda';

  @override
  String shoppingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos',
      one: 'artículo',
    );
    return '$count $_temp0';
  }

  @override
  String get shoppingBySection => 'Por Sección';

  @override
  String get shoppingByRecipe => 'Por Receta';

  @override
  String get shoppingUngrouped => 'Sin Agrupar';

  @override
  String get shoppingOrderOnline => 'Pedir en línea';

  @override
  String get shoppingEditItem => 'Editar Artículo';

  @override
  String get shoppingItemName => 'Nombre del artículo';

  @override
  String get shoppingSelectCategory => 'Seleccionar categoría';

  @override
  String get shoppingAddedManually => 'Agregado manualmente';

  @override
  String get shoppingEmptyList => 'Tu lista está vacía';

  @override
  String get shoppingEmptyHint => 'Toca + para agregar artículos o añade ingredientes de tus recetas';

  @override
  String get shoppingAddHint => 'Presiona Enter o toca enviar para agregar, luego escribe el siguiente';

  @override
  String get categoryDeli => 'Fiambres';

  @override
  String get categoryBreakfast => 'Desayuno y Cereales';

  @override
  String get categoryCanned => 'Enlatados y Sopas';

  @override
  String get categoryCondiments => 'Condimentos, Salsas y Especias';

  @override
  String get categoryAlcohol => 'Cerveza, Vino y Licores';

  @override
  String get categoryBaby => 'Bebé';

  @override
  String get categoryBeauty => 'Belleza y Cuidado Personal';

  @override
  String get categoryHousehold => 'Artículos del Hogar';

  @override
  String get categoryPet => 'Mascotas';

  @override
  String importFromPlatform(String platform) {
    return 'Importar desde $platform';
  }

  @override
  String importFromApp(String app) {
    return 'Importar desde $app';
  }

  @override
  String get helpAddingRecipes => 'Agregar Recetas';

  @override
  String get helpAddingRecipesDesc => 'Toca el botón + en cualquier libro de recetas para agregar una receta. Puedes importar desde URLs, tomar fotos o ingresar manualmente.';

  @override
  String get helpImporting => 'Importar desde Apps';

  @override
  String get helpImportingDesc => 'Comparte una receta desde Instagram, TikTok o cualquier sitio web directamente a Recipe Spellbook.';

  @override
  String get helpMealPlanning => 'Planificación de Comidas';

  @override
  String get helpMealPlanningDesc => 'Toca la pestaña Plan de Comidas para planificar tus comidas de la semana. Toca + en cualquier día para agregar recetas.';

  @override
  String get helpShopping => 'Listas de Compras';

  @override
  String get helpShoppingDesc => 'Agrega ingredientes de recetas a tu lista de compras. Los artículos se organizan por sección de la tienda.';

  @override
  String get helpSyncing => 'Sincronización';

  @override
  String get helpSyncingDesc => 'Con Premium, tus recetas, recetarios y fotos se sincronizan automáticamente en todos tus dispositivos.';

  @override
  String get helpContactUs => 'Contáctanos';

  @override
  String get helpContactUsDesc => '¿Tienes preguntas o comentarios? Escríbenos a support@recipespellbook.app';

  @override
  String get navCommunity => 'Comunidad';

  @override
  String get navMore => 'Más';

  @override
  String get navComingSoon => 'Próximamente';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keyShift => 'Mayús';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyEsc => 'Esc';

  @override
  String get keyEnter => 'Intro';

  @override
  String get keyDelete => 'Supr';

  @override
  String get keySpace => 'Espacio';

  @override
  String get sidebarLibrary => 'Biblioteca';

  @override
  String get sidebarPlan => 'Planificación';

  @override
  String get sidebarDiscover => 'Descubrir';

  @override
  String get sidebarAllRecipes => 'Todas las recetas';

  @override
  String get sidebarCollapse => 'Contraer barra lateral';

  @override
  String get sidebarExpand => 'Expandir barra lateral';

  @override
  String get sidebarSwitchCookbook => 'Cambiar de recetario';

  @override
  String get sidebarManageCookbooks => 'Gestionar recetarios';

  @override
  String get sidebarSignInToSync => 'Inicia sesión para sincronizar';

  @override
  String get syncStatusJustNow => 'Sincronizado hace un momento';

  @override
  String syncStatusMinutes(int minutes) {
    return 'Sincronizado hace $minutes min';
  }

  @override
  String syncStatusHours(int hours) {
    return 'Sincronizado hace $hours h';
  }

  @override
  String get syncStatusLocal => 'Guardado en este dispositivo';

  @override
  String get paletteHint => 'Buscar recetas y comandos…';

  @override
  String get paletteSectionRecent => 'Recientes';

  @override
  String get paletteSectionGoTo => 'Ir a';

  @override
  String get paletteSectionActions => 'Acciones';

  @override
  String get paletteSectionRecipes => 'Recetas';

  @override
  String get paletteImportSubtitle => 'Desde un enlace, una foto o un archivo';

  @override
  String get paletteAdvancedSearch => 'Buscar con filtros';

  @override
  String get paletteToggleTheme => 'Cambiar entre claro y oscuro';

  @override
  String get paletteAppearance => 'Apariencia';

  @override
  String paletteSearchAll(String query) {
    return 'Buscar “$query” en todas las recetas';
  }

  @override
  String get paletteNoMatches => 'Sin resultados';

  @override
  String get paletteNavigateHint => 'Navegar';

  @override
  String get paletteOpenHint => 'Abrir';

  @override
  String get shortcutsTitle => 'Atajos de teclado';

  @override
  String get shortcutsGeneral => 'General';

  @override
  String get shortcutsNavigation => 'Navegación';

  @override
  String get shortcutsRecipes => 'Recetas';

  @override
  String get shortcutsShopping => 'Compras';

  @override
  String get shortcutsEditor => 'Editor';

  @override
  String get shortcutCommandPalette => 'Paleta de comandos';

  @override
  String get shortcutNewRecipe => 'Nueva receta';

  @override
  String get shortcutToggleSidebar => 'Mostrar u ocultar la barra lateral';

  @override
  String get shortcutGoBack => 'Volver';

  @override
  String get shortcutDismiss => 'Cerrar';

  @override
  String get shortcutMoveSelection => 'Mover la selección';

  @override
  String get shortcutOpenRecipe => 'Abrir receta';

  @override
  String get shortcutAddToSelection => 'Agregar a la selección';

  @override
  String get shortcutRangeSelect => 'Seleccionar un rango';

  @override
  String get shortcutClick => 'Clic';

  @override
  String get shortcutTrash => 'Mover a la papelera';

  @override
  String get shortcutAddItem => 'Agregar artículo';

  @override
  String get shortcutToggleItem => 'Marcar artículo';

  @override
  String get shortcutSaveRecipe => 'Guardar receta';

  @override
  String get windowMinimize => 'Minimizar';

  @override
  String get windowMaximize => 'Maximizar';

  @override
  String get windowRestore => 'Restaurar';

  @override
  String get windowClose => 'Cerrar';

  @override
  String selectionCount(int count) {
    return 'Seleccionados: $count';
  }

  @override
  String get selectionClear => 'Quitar selección';

  @override
  String get selectAction => 'Seleccionar';

  @override
  String get homeGreetingMorning => 'Buenos días';

  @override
  String get homeGreetingAfternoon => 'Buenas tardes';

  @override
  String get homeGreetingEvening => 'Buenas noches';

  @override
  String get homeNextSevenDays => 'Próximos 7 días';

  @override
  String get homeOpenList => 'Abrir lista';

  @override
  String get homeAllCaughtUp => 'Todo listo';

  @override
  String homeToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos por comprar',
      one: '1 artículo por comprar',
    );
    return '$_temp0';
  }

  @override
  String homeAndMore(int count) {
    return '+$count más';
  }

  @override
  String get homeNothingPlanned => 'Nada planificado';

  @override
  String get homePlanAMeal => 'Planificar una comida';

  @override
  String get homeJumpBackIn => 'Continúa donde lo dejaste';

  @override
  String shoppingAddNamed(String name) {
    return 'Agregar “$name”';
  }

  @override
  String get shoppingUncheck => 'Devolver a la lista';

  @override
  String cookbooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetarios',
      one: '1 recetario',
    );
    return '$_temp0';
  }

  @override
  String get detailChooseRecipe => 'Elige una receta';

  @override
  String get detailChooseRecipeHint => 'Elige una de la lista para leerla aquí.';

  @override
  String get mealPlanButton => 'Plan de Comidas';

  @override
  String get groceriesButton => 'Compras';

  @override
  String get shareButton => 'Compartir';

  @override
  String get scaleRecipeButton => 'Escalar';

  @override
  String get convertUnitsButton => 'Convertir';

  @override
  String get allergyDismissTooltip => 'Cerrar aviso';

  @override
  String get allergyDisablePrompt => '¿Desactivar esta advertencia permanentemente para esta receta?';

  @override
  String get allergyDisabledForRecipe => 'Advertencia desactivada para esta receta';

  @override
  String get allergyRestoreWarnings => 'Restaurar advertencias';

  @override
  String get recipeDuplicated => 'Receta duplicada';

  @override
  String get recipeDeleted => 'Receta movida a la papelera';

  @override
  String get deleteRecipeTitle => 'Eliminar Receta';

  @override
  String get deleteRecipeConfirm => '¿Estás seguro de que quieres eliminar esta receta? Se moverá a la papelera.';

  @override
  String get addToShoppingListTitle => 'Agregar a Lista de Compras';

  @override
  String get viewList => 'Ver Lista';

  @override
  String get selectItems => 'Seleccionar artículos';

  @override
  String addToListCount(int count) {
    return 'Agregar $count artículos';
  }

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get restore => 'Restaurar';

  @override
  String get unselectAll => 'Deseleccionar Todo';

  @override
  String get deleteStep => 'Eliminar Paso';

  @override
  String get deleteSteps => 'Eliminar Pasos';

  @override
  String get deleteStepConfirm => '¿Eliminar este paso?';

  @override
  String deleteStepsConfirm(int count) {
    return '¿Eliminar $count pasos?';
  }

  @override
  String stepSelected(int count) {
    return '$count seleccionados';
  }

  @override
  String get selectAllSteps => 'Seleccionar Todos';

  @override
  String get gradientBased => 'Degradado';

  @override
  String get gradientBasedDescription => 'Degradado de color basado en tu tema';

  @override
  String get startCooking => 'Empezar a cocinar';

  @override
  String get fontSizeLabel => 'Tamaño de fuente';

  @override
  String get krogerLoginDenied => 'Inicio de sesión en Kroger denegado.';

  @override
  String get krogerNoAuthCode => 'No se recibió código de autorización de Kroger.';

  @override
  String get krogerConnected => '¡Kroger conectado! Ahora puedes enviar artículos directamente a tu carrito.';

  @override
  String get krogerConnectFailed => 'Error al conectar con Kroger. Inténtalo de nuevo.';

  @override
  String get krogerConnecting => 'Conectando con Kroger…';

  @override
  String get krogerExchanging => 'Intercambiando autorización...';

  @override
  String get krogerConnectedTitle => '¡Conectado!';

  @override
  String get krogerConnectionFailed => 'Error de conexión';

  @override
  String get goToShoppingList => 'Ir a la lista de compras';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get scannerCameraError => 'No se pudo iniciar la cámara o el lector de códigos.';

  @override
  String get scannerCameraDenied => 'Permite el acceso a la cámara para Recipe Spellbook en los ajustes del teléfono para escanear.';

  @override
  String get skipForNow => 'Omitir por ahora';

  @override
  String get skipDuplicates => 'Omitir duplicados';

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String get duplicate => 'Duplicado';

  @override
  String recipesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas importadas',
      one: 'receta importada',
    );
    return '$count $_temp0';
  }

  @override
  String importCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Importar $count $_temp0';
  }

  @override
  String get importSelectRecipes => 'Selecciona recetas para importar';

  @override
  String importRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas encontradas',
      one: 'receta encontrada',
    );
    return '$count $_temp0';
  }

  @override
  String importDuplicatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'duplicados',
      one: 'duplicado',
    );
    return '$count $_temp0';
  }

  @override
  String get importCheckingDuplicates => 'buscando duplicados...';

  @override
  String importMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pasos más',
      one: 'paso más',
    );
    return '+$count $_temp0';
  }

  @override
  String get importRenameRecipe => 'Cambiar nombre de la receta';

  @override
  String get importNeedsReview => 'Puede que parte de esto no se haya leído bien. Revisa los ingredientes y los pasos después de importar.';

  @override
  String importingCount(int current, int total) {
    return 'Importando $current de $total...';
  }

  @override
  String get importStopping => 'Deteniendo...';

  @override
  String importStoppedCount(int imported, int total) {
    return '$imported de $total recetas importadas';
  }

  @override
  String importSomeFailed(int imported, int failed) {
    return '$imported importadas, $failed con error';
  }

  @override
  String importImagesNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'imágenes no se pudieron',
      one: 'imagen no se pudo',
    );
    return '$count $_temp0 guardar';
  }

  @override
  String importEntriesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'entradas sin ingredientes ni pasos',
      one: 'entrada sin ingredientes ni pasos',
    );
    return 'Se omitieron $count $_temp0';
  }

  @override
  String get importNothingToImport => 'No se encontró ninguna receta. No hay ingredientes ni pasos que importar.';

  @override
  String get importNoRecipeAtLink => 'No encontramos ninguna receta en ese enlace.';

  @override
  String get importNoRecipeInText => 'No encontramos ninguna receta en ese texto. Necesita los ingredientes o los pasos.';

  @override
  String get importNoRecipeInFile => 'No se encontró ninguna receta en ese archivo.';

  @override
  String get importFileUnreadable => 'No se pudo leer ese archivo.';

  @override
  String get importPdfMobileOnly => 'Los PDF solo se pueden leer en la app móvil. En este dispositivo, copia el texto de la receta y pégalo como texto.';

  @override
  String get importPdfScanMobileOnly => 'Este PDF es un escaneo (imágenes de páginas) que solo la app móvil puede leer. En este dispositivo, copia el texto de la receta y usa Pegar texto.';

  @override
  String get importPhotoMobileOnly => 'Las fotos solo se pueden leer en la app móvil.';

  @override
  String get scanProductNoRecipe => 'Este producto no tiene ingredientes ni información nutricional para guardarlo como receta.';

  @override
  String get productNotFound => 'Producto no encontrado';

  @override
  String barcodeNotFound(String barcode) {
    return 'No se encontró producto para el código de barras:\n$barcode';
  }

  @override
  String get manualEntryHint => 'Puedes ingresar el nombre del producto manualmente.';

  @override
  String get productLookupFailed => 'No se pudo buscar el producto';

  @override
  String get productLookupFailedHint => 'La base de datos de productos no respondió. Revisa tu conexión e inténtalo de nuevo, o escribe tú el nombre del producto.';

  @override
  String get scanAgain => 'Escanear de nuevo';

  @override
  String get enterManually => 'Ingresar manualmente';

  @override
  String get enterProductName => 'Ingresar nombre del producto';

  @override
  String get productName => 'Nombre del producto';

  @override
  String get scanBarcode => 'Escanear código de barras';

  @override
  String get lookingUpProduct => 'Buscando producto...';

  @override
  String get pointCameraBarcode => 'Apunta la cámara al código de barras del producto';

  @override
  String get unknownProduct => 'Producto desconocido';

  @override
  String get nutritionPer100g => 'Nutrición (por 100g)';

  @override
  String get findRecipesWithThis => 'Buscar recetas con esto';

  @override
  String get scanAnother => 'Escanear otro';

  @override
  String get exportFormat => 'Formato de exportación';

  @override
  String get gotIt => 'Entendido';

  @override
  String get calendar => 'Calendario';

  @override
  String get today => 'Hoy';

  @override
  String get shareMealPlan => 'Compartir plan de comidas';

  @override
  String get addWeekToShoppingList => 'Agregar semana a la lista de compras';

  @override
  String get clearThisWeek => '¿Borrar esta semana?';

  @override
  String get clearWeekWarning => 'Esto eliminará todas las comidas planificadas para esta semana. No se puede deshacer.';

  @override
  String get goToToday => 'Ir a hoy';

  @override
  String get addAnotherMeal => 'Agregar otra comida';

  @override
  String get meal => 'Comida';

  @override
  String get noMealsPlanned => 'No hay comidas planificadas';

  @override
  String get tapToAddMeal => 'Toca + para agregar una comida para este día';

  @override
  String get addMeal => 'Agregar comida';

  @override
  String addToDay(String dayName) {
    return 'Agregar al $dayName';
  }

  @override
  String get searchRecipes => 'Buscar recetas...';

  @override
  String get noRecipesFound => 'No se encontraron recetas';

  @override
  String get exitShoppingListGenerator => '¿Salir del generador de lista de compras?';

  @override
  String get actionExit => 'Salir';

  @override
  String get shoppingListGenerator => 'Generador de lista de compras';

  @override
  String reviewAndAdd(int count) {
    return 'Revisar y agregar ($count artículos)';
  }

  @override
  String addItemsToList(int count) {
    return 'Agregar $count artículos a la lista';
  }

  @override
  String addedItemsToShoppingList(int count) {
    return '$count artículos agregados a la lista de compras';
  }

  @override
  String get createNewList => 'Crear nueva lista';

  @override
  String get listName => 'Nombre de la lista';

  @override
  String get manage => 'Gestionar';

  @override
  String get myPantry => 'Mi despensa';

  @override
  String get itemsAlwaysOnHand => 'Artículos que siempre tienes a mano';

  @override
  String get whatToDelete => '¿Qué te gustaría eliminar?';

  @override
  String get localData => 'Datos locales';

  @override
  String get localDataDesc => 'Elimina recetas, recetarios, planes de comidas y listas de compras solo en este dispositivo. Los datos en la nube se mantienen intactos y se volverán a sincronizar.';

  @override
  String get allData => 'Todos los datos';

  @override
  String get allDataDesc => 'Elimina permanentemente TODO: datos locales, datos en la nube y tu cuenta. Empiezas totalmente de cero.';

  @override
  String get allDataWarningTitle => 'Esto eliminará todo';

  @override
  String get allDataWarningCloudData => 'Todas las recetas, libros de cocina y planes de comidas sincronizados';

  @override
  String get allDataWarningLocalData => 'Todos los datos locales en este dispositivo';

  @override
  String get allDataWarningAccount => 'Tu cuenta (la suscripción se restaura automáticamente al iniciar sesión)';

  @override
  String get allDataWarningSettings => 'Todas las configuraciones y preferencias de la app';

  @override
  String get allDataIUnderstand => 'Entiendo que esto eliminará permanentemente todos mis datos';

  @override
  String get allDataNoUndo => 'Entiendo que esta acción no se puede deshacer';

  @override
  String get localNoCloudWarning => 'No tienes Cloud Sync, así que no hay copia de seguridad de la cual recuperar';

  @override
  String permanentDeleteWarning(String scope) {
    return 'Esto eliminará permanentemente $scope. No se puede deshacer.';
  }

  @override
  String get dataResetComplete => 'Restablecimiento de datos completado';

  @override
  String get noThanks => 'No, gracias';

  @override
  String importFailed(String error) {
    return 'Error de importación: $error';
  }

  @override
  String get yesAddThem => 'Sí, agregarlos';

  @override
  String get nutritionDisplay => 'Visualización nutricional';

  @override
  String get nutritionDisplaySubtitle => 'Estilo de gráfico, nutrientes visibles';

  @override
  String get storeIntegrations => 'Integraciones de tiendas';

  @override
  String get instacart => 'Instacart';

  @override
  String get kroger => 'Kroger';

  @override
  String get connected => 'Conectado';

  @override
  String get setCustomApiKey => 'Configurar clave API personalizada';

  @override
  String get useOwnInstacartKey => 'Usa tu propia clave de Instacart Connect';

  @override
  String get instacartApiKey => 'Clave API de Instacart';

  @override
  String get resetToDefaultKey => 'Restablecer clave predeterminada';

  @override
  String get removeCustomKey => 'Eliminar clave personalizada, usar la integrada';

  @override
  String get signInToKroger => 'Iniciar sesión en Kroger';

  @override
  String get connectToAddItems => 'Conéctate para agregar artículos a tu carrito';

  @override
  String get setPreferredStore => 'Configurar tienda preferida';

  @override
  String get searchByZipCode => 'Buscar por código postal';

  @override
  String get disconnect => 'Desconectar';

  @override
  String get apiKeySaved => 'Clave API guardada';

  @override
  String get findYourKrogerStore => 'Encuentra tu tienda Kroger';

  @override
  String get enterZipCode => 'Ingresa el código postal';

  @override
  String storeSet(String name) {
    return 'Tienda configurada: $name';
  }

  @override
  String get menuImportSubtitle => 'Instagram, TikTok, sitios web...';

  @override
  String get menuSyncToMobile => 'Sincronizar con móvil';

  @override
  String get menuSyncToDesktop => 'Sincronizar con escritorio';

  @override
  String get menuTransferToPhone => 'Transferir datos a tu teléfono';

  @override
  String get menuTransferToDevice => 'Transferir datos a otro dispositivo';

  @override
  String get menuProfile => 'Perfil';

  @override
  String get menuProfileSubtitle => 'Ver tus estadísticas y progreso';

  @override
  String get menuAchievementsSubtitle => 'Desbloquea recompensas';

  @override
  String get menuCosmetics => 'Cosméticos';

  @override
  String get menuCosmeticsSubtitle => 'Personaliza tu apariencia';

  @override
  String get menuLeaderboardsSubtitle => 'Compite con otros';

  @override
  String get menuBossBattles => 'Batallas de Jefes';

  @override
  String get menuBossBattlesSubtitle => 'Desafíos épicos de cocina';

  @override
  String get menuImportRecipes => 'Importar Recetas';

  @override
  String get menuHelpSupport => 'Ayuda y Soporte';

  @override
  String menuAppVersion(String version) {
    return 'Recipe Spellbook v$version';
  }

  @override
  String get menuShareApp => 'Compartir Recipe Spellbook';

  @override
  String get menuShareSubtitle => '¡Invita a tus amigos y familiares a cocinar juntos!';

  @override
  String get menuShareMessage => '¡Mira Recipe Spellbook, la mejor app de recetas! https://recipespellbook.app/get';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get helpFromWebsite => 'Desde un sitio web';

  @override
  String get helpFromWebsiteDesc => 'Toca + en cualquier recetario, luego pega la URL. Funciona con la mayoría de sitios de recetas.';

  @override
  String get helpFromSocial => 'Desde Instagram o TikTok';

  @override
  String get helpFromSocialDesc => 'Copia el enlace de una publicación, luego toca + y pégalo.';

  @override
  String get helpFromPhoto => 'Desde una foto';

  @override
  String get helpFromPhotoDesc => 'Toma una foto de una receta. Toca + y elige Imagen para escanearla con OCR.';

  @override
  String get helpFromPdf => 'Desde un PDF';

  @override
  String get helpFromPdfDesc => 'Toca + y elige Archivo para importar una receta en PDF.';

  @override
  String get helpFromText => 'Desde texto';

  @override
  String get helpFromTextDesc => 'Copia el texto de la receta, toca + y Pegar.';

  @override
  String get helpFromPaprika => 'Desde Paprika';

  @override
  String get helpFromPaprikaDesc => 'En Paprika, ve a Exportar y elige formato \"HTML\". Luego toca + e importa.';

  @override
  String get helpFromOtherApps => 'Desde otras apps';

  @override
  String get helpFromOtherAppsDesc => 'La mayoría de apps exportan como HTML o texto. Exporta e importa aquí con +.';

  @override
  String get helpCloudSync => 'Sincronización en la Nube';

  @override
  String get accountTitle => 'Cuenta';

  @override
  String get accountCloudSync => 'Sincronización en la nube';

  @override
  String get accountSyncNow => 'Sincronizar ahora';

  @override
  String get accountIntegrations => 'Integraciones';

  @override
  String get accountDangerZone => 'Zona de peligro';

  @override
  String get purchasesRestored => '¡Compras restauradas con éxito!';

  @override
  String get noPurchasesFound => 'No se encontraron compras anteriores.';

  @override
  String get restoreFailed => 'Error al restaurar. Inténtalo de nuevo.';

  @override
  String get restorePurchasesLong => 'Restaurar compras';

  @override
  String get cancelled => 'Cancelada';

  @override
  String get accessUntil => 'acceso hasta';

  @override
  String get renews => 'Se renueva';

  @override
  String get plan => 'Plan';

  @override
  String get upgradeDescription => 'Desbloquea sincronización en la nube, importación inteligente y más.';

  @override
  String get syncDescription => 'Mantén tus recetas sincronizadas entre dispositivos.';

  @override
  String get sync => 'Sincronizar';

  @override
  String get signInToSync => 'Inicia sesión para sincronizar';

  @override
  String get signInSyncDesc => 'Respalda tus recetas, sincroniza entre dispositivos y desbloquea funciones premium.';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get signOutQuestion => '¿Cerrar sesión?';

  @override
  String get signOutDesc => 'Tus recetas permanecen en este dispositivo. Puedes volver a iniciar sesión en cualquier momento.';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountQuestion => '¿Eliminar cuenta?';

  @override
  String get deleteAccountDesc => 'Esto elimina permanentemente tu cuenta y todos los datos sincronizados.\n\nLas recetas locales NO se eliminarán.';

  @override
  String get deletePermanently => 'Eliminar permanentemente';

  @override
  String get deleteAccountFailed => 'Error al eliminar la cuenta. Inténtalo de nuevo.';

  @override
  String get signInToApp => 'Inicia sesión en Recipe Spellbook';

  @override
  String get signInSyncLong => 'Sincroniza tus recetas, desbloquea respaldos en la nube y accede a funciones Pro.';

  @override
  String get recipesStayOnDevice => 'Tus recetas permanecen en este dispositivo incluso sin cuenta.';

  @override
  String get upgradeToPro => 'Mejorar a Pro';

  @override
  String get affluentLabsPro => 'Affluent Labs Pro';

  @override
  String cancelledAccessUntil(String date) {
    return 'Cancelada: acceso hasta $date';
  }

  @override
  String get lifetimeNeverExpires => 'Vitalicia: nunca expira';

  @override
  String renewsDate(String date) {
    return 'Se renueva $date';
  }

  @override
  String get manageSubscription => 'Gestionar Suscripción';

  @override
  String get tierPremium => 'Premium';

  @override
  String get tierStandard => 'Estándar';

  @override
  String get tierBasic => 'Básico';

  @override
  String get tierFree => 'Gratuito';

  @override
  String tierPlan(String tier) {
    return 'Plan $tier';
  }

  @override
  String get upgradeArrow => 'Mejorar →';

  @override
  String get syncNow => 'Sincronizar Ahora';

  @override
  String get syncing => 'Sincronizando...';

  @override
  String lastSynced(String time) {
    return 'Última sincronización $time';
  }

  @override
  String get notYetSynced => 'Aún no sincronizado';

  @override
  String get cloudSyncSection => 'SINCRONIZACIÓN';

  @override
  String get noRecipesPlannedThisWeek => 'No hay recetas planeadas esta semana';

  @override
  String get todayBadge => 'HOY';

  @override
  String get noCourseAssigned => 'Sin Curso Asignado';

  @override
  String get uncategorized => 'Sin Categoría';

  @override
  String get allRecipesHaveCourse => '¡Todas las recetas tienen curso!';

  @override
  String get allRecipesCategorized => '¡Todas las recetas están categorizadas!';

  @override
  String get greatJobOrganizing => '¡Buen trabajo organizando tus recetas!';

  @override
  String countOfTotal(int count, int total) {
    return '$count de $total';
  }

  @override
  String get tapToAssignCourse => 'Toca para asignar un curso';

  @override
  String get tapToAssignCategory => 'Toca para asignar una categoría';

  @override
  String deleteCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '¿Eliminar $count $_temp0?';
  }

  @override
  String countRecipesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas movidas',
      one: 'receta movida',
    );
    return '$count $_temp0 a la papelera';
  }

  @override
  String get setCourse => 'Establecer Curso';

  @override
  String get setCategory => 'Establecer Categoría';

  @override
  String courseSetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Curso establecido para $count $_temp0';
  }

  @override
  String categorySetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Categoría establecida para $count $_temp0';
  }

  @override
  String countRecipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas marcadas',
      one: 'receta marcada',
    );
    return '$count $_temp0 como favorita';
  }

  @override
  String get bulkCourse => 'Curso';

  @override
  String get bulkCategory => 'Categoría';

  @override
  String get bulkFavorite => 'Favorito';

  @override
  String get aiImportTitle => 'Importar desde IA';

  @override
  String get aiCopyPrompt => 'Copiar el prompt';

  @override
  String get aiCopyPromptSubtitle => 'Pégalo en ChatGPT, Claude, Gemini o cualquier IA junto con tu receta.';

  @override
  String get aiCopied => '¡Copiado!';

  @override
  String get aiCopyToClipboard => 'Copiar Prompt al Portapapeles';

  @override
  String get aiPreviewPrompt => 'Vista previa del prompt';

  @override
  String get aiPasteOutput => 'Pegar la salida de la IA';

  @override
  String get aiPasteSubtitle => 'Pega el JSON que te dio la IA, o importa un archivo .json.';

  @override
  String get aiPasteFirst => 'Pega o carga JSON primero.';

  @override
  String aiFailedReadFile(String error) {
    return 'Error al leer archivo: $error';
  }

  @override
  String get aiUntitledRecipe => 'Receta sin título';

  @override
  String get aiImporting => 'Importando...';

  @override
  String get aiImportToCookbook => 'Importar al Recetario';

  @override
  String get aiImportSuccess => '¡Receta importada exitosamente!';

  @override
  String aiImportedInto(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas importadas en $cookbook.',
      one: 'Receta importada en $cookbook.',
    );
    return '$_temp0';
  }

  @override
  String get aiNoCookbook => 'No hay ningún recetario donde importar. Agrega un recetario primero.';

  @override
  String get aiPreviewImport => 'Vista previa e Importar';

  @override
  String get aiPromptCopied => '¡Prompt copiado! Pégalo en cualquier IA con tu receta.';

  @override
  String get aiLoadJsonFile => 'Cargar archivo .json';

  @override
  String get aiPaste => 'Pegar';

  @override
  String get aiTipsTitle => 'Consejos';

  @override
  String get aiTip1 => 'Funciona con ChatGPT, Claude, Gemini, Copilot o cualquier IA';

  @override
  String get aiTip2 => 'También puedes tomar una foto y pegarla con el prompt';

  @override
  String get aiTip3 => 'La IA convertirá recetas escritas a mano, impresas o de la web';

  @override
  String get aiTip4 => 'Si el JSON tiene errores, pídele a la IA que lo corrija';

  @override
  String aiServingsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porciones',
      one: 'porción',
    );
    return '$count $_temp0';
  }

  @override
  String aiPrepLabel(String minutes) {
    return '$minutes min de prep.';
  }

  @override
  String aiCookLabel(String minutes) {
    return '${minutes}m cocción';
  }

  @override
  String aiIngredientsCount(int count) {
    return 'Ingredientes ($count)';
  }

  @override
  String aiStepsCount(int count) {
    return 'Pasos ($count)';
  }

  @override
  String get restoreAllWarnings => 'Restaurar Todas las Advertencias';

  @override
  String get warningsRestoredForRecipe => 'Advertencias restauradas para la receta';

  @override
  String get restoreAllWarningsQuestion => '¿Restaurar Todas las Advertencias?';

  @override
  String get restoreAll => 'Restaurar Todas';

  @override
  String get allWarningsRestored => 'Todas las advertencias restauradas';

  @override
  String dismissedWarnings(int count) {
    return '$count descartadas';
  }

  @override
  String get restoringPurchases => 'Restaurando compras...';

  @override
  String get restorePurchases => 'Restaurar';

  @override
  String get compareAllPlans => 'Comparar todos los planes';

  @override
  String get oneTimeTab => 'Único';

  @override
  String get payOnceKeepForever => 'Paga una vez, quédate para siempre';

  @override
  String get cloudSyncFreeTrial => 'Prueba gratis durante 1 semana';

  @override
  String get cloudSyncFeature => 'Sincronización en la Nube';

  @override
  String get cloudSyncFamilyFeature => 'Sincronización+';

  @override
  String get unableToLoadProducts => 'No se pudieron cargar los productos. Inténtalo de nuevo.';

  @override
  String get noOfferingsAvailable => 'No hay ofertas disponibles. Inténtalo más tarde.';

  @override
  String purchaseFailed(String error) {
    return 'Error en la compra: $error';
  }

  @override
  String get hintProductExample => 'ej., Salsa de Pasta Orgánica';

  @override
  String get previewPhoto => 'Vista Previa';

  @override
  String get retake => 'Repetir';

  @override
  String get usePhoto => 'Usar Foto';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get chooseFromGallery => 'Elegir de la galería';

  @override
  String get removeImage => 'Eliminar imagen';

  @override
  String get tipsPlaceholder => 'Consejos, variaciones, almacenamiento...';

  @override
  String get totalCalories => 'Cal totales';

  @override
  String get caloriesPerServing => 'Cal/porción';

  @override
  String get totalNutrition => 'Total';

  @override
  String get linkRecipe => 'Vincular Receta';

  @override
  String get addIngredient => 'Añadir Ingrediente';

  @override
  String get searchRecipesToLink => 'Buscar recetas para vincular...';

  @override
  String linkToIngredient(String name) {
    return 'Vincular a \"$name\"';
  }

  @override
  String errorSavingRecipe(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String deleteSelectedCount(int count) {
    return 'Eliminar $count';
  }

  @override
  String get takeAPhoto => 'Tomar una foto';

  @override
  String get defaultLabel => 'Predeterminado';

  @override
  String get scaleRecipe => 'Escalar Receta';

  @override
  String get scaleHint => 'ej., 2.5';

  @override
  String get badgePinned => 'Fijadas';

  @override
  String get badgeRecentlyViewed => 'Vistas Recientemente';

  @override
  String get displayOptions => 'Opciones de Visualización';

  @override
  String get showMealPlan => 'Mostrar Plan de Comidas';

  @override
  String get showMealPlanSubtitle => 'Mostrar recetas programadas para hoy';

  @override
  String get showPinnedRecipes => 'Mostrar Recetas Fijadas';

  @override
  String get showPinnedSubtitle => 'Mostrar recetas que has fijado';

  @override
  String get showRecentHistory => 'Mostrar Historial Reciente';

  @override
  String get showRecentSubtitle => 'Mostrar recetas vistas recientemente';

  @override
  String versionLabel(String version) {
    return 'Versión $version';
  }

  @override
  String get measurementsUS => 'tazas, cucharadas, onzas, °F';

  @override
  String get measurementsMetric => 'mililitros, gramos, °C';

  @override
  String defaultRecipesImported(int count) {
    return '¡$count recetas predeterminadas importadas!';
  }

  @override
  String get shoppingListGeneratorTitle => 'Generador de Lista de Compras';

  @override
  String get exitShoppingListGeneratorQuestion => '¿Salir del Generador?';

  @override
  String reviewAndAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos',
      one: 'artículo',
    );
    return 'Revisar y añadir ($count $_temp0)';
  }

  @override
  String addedTotalItemsToList(int count) {
    return '$count artículos añadidos a la lista';
  }

  @override
  String scaleMultiplier(String scale) {
    return '${scale}x';
  }

  @override
  String get printIngredients => 'Ingredientes';

  @override
  String get printInstructions => 'Instrucciones';

  @override
  String get printNotes => 'Notas';

  @override
  String printPrep(int minutes) {
    return 'Preparación: $minutes min';
  }

  @override
  String printCook(int minutes) {
    return 'Cocción: $minutes min';
  }

  @override
  String get printFooter => 'Impreso desde Recipe Spellbook';

  @override
  String printPage(int current, int total) {
    return 'Página $current de $total';
  }

  @override
  String get menuNavigation => 'NAVEGACIÓN';

  @override
  String get menuImport => 'IMPORTAR';

  @override
  String get menuKitchenBuddyMode => 'KITCHEN BUDDY';

  @override
  String get menuSocial => 'SOCIAL';

  @override
  String get menuApp => 'APP';

  @override
  String get historyCount => 'Cantidad de historial';

  @override
  String get historyCountSubtitle => 'Número máximo de recetas recientes a mostrar';

  @override
  String get restoreAllWarningsDesc => 'Esto reactivará las advertencias de alergia para todas las recetas.';

  @override
  String get signInToContinue => 'Inicia sesión para continuar';

  @override
  String get signInForPurchaseDesc => 'Se requiere una cuenta antes de comprar para que tu suscripción quede vinculada entre dispositivos.';

  @override
  String get menuAchievements => 'Logros';

  @override
  String get menuLeaderboards => 'Clasificaciones';

  @override
  String get requiresPremium => 'Requiere Premium';

  @override
  String deleteCount(int count) {
    return 'Eliminar $count';
  }

  @override
  String get tapToSelectPhoto => 'Toca para seleccionar de la galería o cámara';

  @override
  String get rating => 'Calificación';

  @override
  String get usUnits => 'tazas, cucharadas, onzas, °F';

  @override
  String get metricUnits => 'mililitros, gramos, °C';

  @override
  String selectedCount(int count) {
    return '$count seleccionado(s)';
  }

  @override
  String deleteRecipesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '¿Eliminar $count $_temp0?';
  }

  @override
  String courseSetForRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Plato establecido para $count $_temp0';
  }

  @override
  String get recipeImportedSuccess => '¡Receta importada exitosamente!';

  @override
  String get promptCopied => '¡Prompt copiado! Pégalo en cualquier IA con tu receta.';

  @override
  String get importFromAI => 'Importar desde IA';

  @override
  String get paste => 'Pegar';

  @override
  String get previewAndImport => 'Vista previa e importar';

  @override
  String get signInDescription => 'Respalda tus recetas, sincroniza entre dispositivos y desbloquea funciones premium.';

  @override
  String get signOutConfirmTitle => '¿Cerrar sesión?';

  @override
  String get signOutConfirmMessage => 'Tus recetas permanecen en este dispositivo. Puedes iniciar sesión en cualquier momento para reactivar la sincronización.';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar cuenta?';

  @override
  String get deleteAccountConfirmMessage => 'Esto eliminará permanentemente tu cuenta y todos los datos sincronizados de nuestros servidores.\n\nLas recetas almacenadas localmente en este dispositivo NO se eliminarán.';

  @override
  String planLabel(String label) {
    return 'Plan $label';
  }

  @override
  String permanentlyDeleteWarning(String scope) {
    return 'Esto eliminará permanentemente $scope. Esta acción no se puede deshacer.';
  }

  @override
  String recipesMovedToTrash(int count) {
    return 'Las recetas se moverán a la papelera. Puedes restaurarlas después.';
  }

  @override
  String recipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas añadidas',
      one: 'receta añadida',
    );
    return '$count $_temp0 a favoritos';
  }

  @override
  String get upgradeRecipeSpellbook => 'Mejorar Recipe Spellbook';

  @override
  String get choosePlanSubtitle => 'Elige el plan que se adapte a tu cocina';

  @override
  String get bestValue => 'MEJOR VALOR';

  @override
  String get save16Badge => 'AHORRA 16%';

  @override
  String get monthly => 'Mensual';

  @override
  String get signInRequiredBeforePurchase => 'Inicio de sesión requerido antes de la compra';

  @override
  String get terms => 'Términos';

  @override
  String get privacy => 'Privacidad';

  @override
  String get comparePlans => 'Comparar planes';

  @override
  String get featureCloudSyncPersonal => 'Sincronización en la nube (personal)';

  @override
  String get featurePhotosOnSteps => 'Fotos en los pasos';

  @override
  String get featureCloudStorageLimited => 'Almacenamiento en la nube: limitado';

  @override
  String get featureFamilySharing5 => 'Compartir en familia (30 miembros)';

  @override
  String get featureCloudStorage => 'Almacenamiento en la nube';

  @override
  String get featureSharedLists => 'Listas de compras compartidas';

  @override
  String get featureSharedCookbooks => 'Recetarios compartidos';

  @override
  String get featureSharedMealPlan => 'Planificación de comidas compartida';

  @override
  String get featureAutoBackups => 'Copias de seguridad automáticas';

  @override
  String get featureFamilySharing10 => 'Compartir en familia (10 miembros)';

  @override
  String get featurePrioritySync => 'Rendimiento de sincronización prioritario';

  @override
  String get featureFutureAdvanced => 'Funciones avanzadas futuras incluidas';

  @override
  String get tierCloudSync => 'Cloud\nSync';

  @override
  String get tierCloudSyncPlus => 'Cloud\nSync+';

  @override
  String get comparePrice => 'Precio';

  @override
  String get compareDeviceTransfer => 'Transferencia de dispositivo';

  @override
  String get qrCode => 'Código QR';

  @override
  String get cloud => 'Nube';

  @override
  String get comparePhotoStorage => 'Almacenamiento de fotos';

  @override
  String get compareStepPhotos => 'Fotos de pasos';

  @override
  String get compareFamilySharing => 'Compartir en familia';

  @override
  String get compareSharedLists => 'Listas compartidas';

  @override
  String get compareSharedCookbooks => 'Recetarios compartidos';

  @override
  String get compareSharedMealPlan => 'Plan de comidas compartido';

  @override
  String get compareBackups => 'Copias de seguridad';

  @override
  String get compareCloudStorage => 'Almacenamiento en la nube';

  @override
  String get compareCloudStorageBasic => 'Básico';

  @override
  String get compareCloudStorageStandard => 'Estándar';

  @override
  String get compareCloudStorageExtended => 'Extendido';

  @override
  String get printOf => 'de';

  @override
  String get printRecipe => 'Imprimir';

  @override
  String get stackedLayout => 'Diseño apilado';

  @override
  String get tabbedLayout => 'Diseño con pestañas';

  @override
  String get printLabelIngredients => 'Ingredientes';

  @override
  String get printLabelInstructions => 'Instrucciones';

  @override
  String get printLabelNotes => 'Notas';

  @override
  String get printLabelPrep => 'Preparación';

  @override
  String get printLabelCook => 'Cocción';

  @override
  String get printLabelFooter => 'Impreso desde Recipe Spellbook';

  @override
  String get printLabelPage => 'Página';

  @override
  String get printLabelOf => 'de';

  @override
  String get smallerText => 'Texto más pequeño';

  @override
  String get largerText => 'Texto más grande';

  @override
  String get textSize => 'Tamaño del texto';

  @override
  String get ingredientPreview => 'Vista previa de ingredientes';

  @override
  String get resetToDefault => 'Restablecer valores predeterminados';

  @override
  String get learnMore => 'Más información';

  @override
  String get retry => 'Reintentar';

  @override
  String get upgrade => 'Mejorar';

  @override
  String get cookingMode => 'Modo de cocina';

  @override
  String get mealTypeDessert => 'Postre';

  @override
  String get noContentToSave => 'No hay contenido para guardar';

  @override
  String get recipeSaved => '¡Receta guardada!';

  @override
  String get qrScanningMobileOnly => 'El escaneo QR solo está disponible en dispositivos móviles.';

  @override
  String get communityComingSoon => '¡Las funciones de comunidad llegarán en una futura actualización!';

  @override
  String somethingWentWrong(String error) {
    return 'Algo salió mal: $error';
  }

  @override
  String starterRecipesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'añadieron',
      one: 'añadió',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas iniciales',
      one: 'receta inicial',
    );
    return '¡Se $_temp0 $count $_temp1! 🎉';
  }

  @override
  String get enterAtLeastOneNutrient => 'Ingrese al menos calorías o un macronutriente';

  @override
  String addedToMealPlan(String mealType, String date) {
    return 'Añadido a $mealType el $date';
  }

  @override
  String get noItemsFoundInText => 'No se encontraron elementos en el texto';

  @override
  String get noTextFoundInImage => 'No se encontró texto en la imagen';

  @override
  String get addDayToShoppingList => 'Agregar día a la lista de compras';

  @override
  String get sendDayToShoppingList => 'Enviar día a la lista de compras';

  @override
  String get sectionSchedule => 'Programación';

  @override
  String get sectionMeal => 'Comida';

  @override
  String get changeTime => 'Cambiar hora';

  @override
  String get replaceMeal => 'Reemplazar comida';

  @override
  String get cardColor => 'Color de la tarjeta';

  @override
  String get mealColorAuto => 'Automático';

  @override
  String get removeMeal => 'Eliminar comida';

  @override
  String removeMealConfirm(String recipeName) {
    return '¿Eliminar $recipeName de este día?';
  }

  @override
  String get actionRemove => 'Eliminar';

  @override
  String get plannerMealRemoved => 'Comida eliminada';

  @override
  String plannerMealsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comidas eliminadas',
      one: '1 comida eliminada',
    );
    return '$_temp0';
  }

  @override
  String plannerMealsMoved(String date) {
    return 'Movido al $date';
  }

  @override
  String get plannerChangeMealType => 'Cambiar tipo de comida';

  @override
  String get plannerMoveToDate => 'Mover a otra fecha';

  @override
  String get weekStartsOn => 'La semana empieza el';

  @override
  String get monday => 'Lunes';

  @override
  String get saturday => 'Sábado';

  @override
  String get sunday => 'Domingo';

  @override
  String get ingredientHeader => 'Encabezado';

  @override
  String get ingredientHeaderHint => 'ej., Para la salsa';

  @override
  String get settingsWeekStartDay => 'La semana comienza el';

  @override
  String get settingsSurpriseMe => 'Mostrar tarjeta \'Sorpréndeme\'';

  @override
  String get settingsSurpriseMeSubtitle => 'Mostrar tarjeta de sugerencia de recetas en la pantalla de inicio';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsNotifCooking => 'Recordatorios de cocina';

  @override
  String get settingsNotifCookingSubtitle => 'Alertas del plan de comidas y recordatorios de cocina';

  @override
  String get settingsNotifCommunity => 'Novedades de la comunidad';

  @override
  String get settingsNotifCommunitySubtitle => 'Descargas, valoraciones y comentarios en tus recetas';

  @override
  String get settingsNotifAchievements => 'Logros';

  @override
  String get settingsNotifAchievementsSubtitle => 'Logros desbloqueados y alertas de hitos';

  @override
  String get settingsNotifBuddy => 'Recordatorios de misiones';

  @override
  String get settingsNotifBuddySubtitle => 'Reinicio de misiones diarias y recordatorios de XP';

  @override
  String get settingsNotifManagePreferences => 'Administrar preferencias de notificaciones';

  @override
  String get settingsNotifNewDownloads => 'Nuevas descargas';

  @override
  String get settingsNotifNewDownloadsSubtitle => 'Cuando alguien descarga tu receta publicada';

  @override
  String get settingsNotifRatingUpdates => 'Actualizaciones de valoraciones';

  @override
  String get settingsNotifRatingUpdatesSubtitle => 'Cuando tu receta publicada recibe una nueva valoración';

  @override
  String get settingsNotifComments => 'Comentarios';

  @override
  String get settingsNotifCommentsSubtitle => 'Cuando alguien comenta en tu receta';

  @override
  String get settingsNotifSyncNote => 'Las preferencias de notificaciones se sincronizan con tu cuenta.';

  @override
  String get tuesday => 'Martes';

  @override
  String get wednesday => 'Miércoles';

  @override
  String get thursday => 'Jueves';

  @override
  String get friday => 'Viernes';

  @override
  String shoppingAddedToList(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos agregados',
      one: 'artículo agregado',
    );
    return '$count $_temp0 a \"$listName\"';
  }

  @override
  String shoppingAddedAndCombined(int added, int combined, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'artículos agregados',
      one: 'artículo agregado',
    );
    return '$added $_temp0 a \"$listName\", $combined combinados';
  }

  @override
  String shoppingItemsUpdated(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos actualizados',
      one: 'artículo actualizado',
    );
    return '$count $_temp0 en \"$listName\"';
  }

  @override
  String shoppingAddError(String message) {
    return 'Error: $message';
  }

  @override
  String get editCookbook => 'Editar libro de cocina';

  @override
  String get newCookbook => 'Nuevo libro de cocina';

  @override
  String get tapToAddCoverImage => 'Toca para agregar imagen de portada';

  @override
  String get cookbookDescriptionLabel => 'Descripción';

  @override
  String get cookbookDescriptionHint => 'Una colección de recetas...';

  @override
  String get cookbookNameRequired => 'Por favor ingresa un nombre';

  @override
  String get addCover => 'Agregar portada';

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '$count $_temp0';
  }

  @override
  String cookbookDeleteWithRecipes(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'moverán',
      one: 'moverá',
    );
    return 'Este recetario contiene $count $_temp0. Se $_temp1 a la papelera.\n\n¿Estás seguro de que quieres eliminar \"$name\"?';
  }

  @override
  String cookbookDeleteConfirmNamed(String name) {
    return '¿Estás seguro de que quieres eliminar \"$name\"?';
  }

  @override
  String get cookbookLeave => 'Salir del recetario';

  @override
  String cookbookLeaveConfirm(String name) {
    return '¿Salir de \"$name\"? Desaparece de este dispositivo y el propietario conserva todas sus recetas. Para recuperarlo, pide una nueva invitación.';
  }

  @override
  String get cookbookLeaveFailed => 'No se pudo salir del recetario. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get shareCookbook => 'Compartir libro de cocina';

  @override
  String get cookbookEmpty => 'Este libro no tiene recetas para compartir';

  @override
  String get recipes => 'recetas';

  @override
  String get sendSuggestion => 'Enviar una sugerencia';

  @override
  String get sendSuggestionSubtitle => 'Ayúdanos a mejorar Recipe Spellbook';

  @override
  String get reportBug => 'Reportar un error';

  @override
  String get reportBugSubtitle => '¿Algo no funciona bien?';

  @override
  String get joinDiscord => 'Únete a nuestro Discord';

  @override
  String get joinDiscordSubtitle => 'Obtén ayuda, chatea y comparte recetas';

  @override
  String get mealTypeAppetizer => 'Aperitivo';

  @override
  String get allergenContains => 'Contiene';

  @override
  String get settingsIngredientLayout => 'Diseño de ingredientes';

  @override
  String get ingredientLayoutInline => 'En línea: 1 cdta mantequilla';

  @override
  String get ingredientLayoutColumnar => 'Columnas: cantidades alineadas';

  @override
  String get settingsIngredientLayoutDescription => 'Elige cómo se muestran las cantidades y los nombres de los ingredientes en recetas, listas de compras e impresión.';

  @override
  String get ingredientLayoutInlineDescription => 'Cantidad, unidad y nombre fluyen juntos de forma natural';

  @override
  String get ingredientLayoutColumnarDescription => 'Las cantidades se alinean en una columna fija para facilitar la lectura';

  @override
  String get ingredientLayoutInfoText => 'Esta configuración se aplica a la vista de recetas, al generador de listas de compras y a las recetas impresas.';

  @override
  String get searchCookbooks => 'Buscar recetarios...';

  @override
  String get aboutWebsite => 'Sitio web';

  @override
  String get aboutPrivacyPolicy => 'Política de privacidad';

  @override
  String get aboutPrivacyPolicySub => 'Cómo manejamos tus datos';

  @override
  String get aboutTermsOfService => 'Términos de servicio';

  @override
  String get aboutTermsOfServiceSub => 'Condiciones de uso';

  @override
  String get aboutCommunity => 'Comunidad';

  @override
  String get aboutCommunitySub => 'Únete a nuestro servidor de Discord';

  @override
  String get aboutReportBug => 'Reportar un error';

  @override
  String get aboutReportBugSub => 'Ayúdanos a mejorar la app';

  @override
  String get aboutRateApp => 'Calificar la app';

  @override
  String get aboutRateAppSub => 'Deja una reseña en la tienda';

  @override
  String get aboutLicenses => 'Licencias de código abierto';

  @override
  String get aboutLicensesSub => 'Software de terceros utilizado';

  @override
  String get sortOrder => 'Ordenar';

  @override
  String get ingredientAddHeader => 'Añadir Sección';

  @override
  String get saveAsRecipe => 'Guardar como receta';

  @override
  String get exportFullBackup => 'Copia de seguridad completa';

  @override
  String get exportCookbooksRecipes => 'Libros de cocina y recetas';

  @override
  String get exportShoppingLists => 'Listas de compras';

  @override
  String get exportMealPlans => 'Planes de comidas';

  @override
  String get exportTags => 'Etiquetas';

  @override
  String get exportCategories => 'Categorías personalizadas';

  @override
  String get exportCourses => 'Cursos personalizados';

  @override
  String get createRecipeManually => 'O crear una receta manualmente';

  @override
  String get transferYourRecipes => 'Transfiere tus recetas';

  @override
  String get transferUpgradeBanner => '¿Quieres sincronización automática? Mejora a Premium para sincronización en la nube en todos tus dispositivos.';

  @override
  String get transferCodeLength => 'El código debe tener 6 caracteres';

  @override
  String get transferItemRecipes => 'Todas las recetas';

  @override
  String get transferItemCookbooks => 'Recetarios y categorías';

  @override
  String get transferItemMealPlans => 'Planes de comidas';

  @override
  String get transferItemShoppingLists => 'Listas de compras';

  @override
  String get transferItemSettings => 'Configuración de la app';

  @override
  String get transferItemAccount => 'Inicio de sesión de cuenta (si el remitente ha iniciado sesión)';

  @override
  String get codeCopied => '¡Código copiado!';

  @override
  String get transferTitle => 'Transferir Datos';

  @override
  String get transferReceiveSubtitle => 'Ingresa un código o escanea el QR del dispositivo emisor';

  @override
  String get transferPreparing => 'Preparando tus datos...';

  @override
  String get transferFailed => 'La transferencia falló';

  @override
  String get transferScanDesc => 'Escanea este QR en tu otro dispositivo, o ingresa el código a continuación.';

  @override
  String get transferReady => 'Listo para transferir';

  @override
  String get transferCodeExpires => 'Este código vale durante 15 minutos';

  @override
  String transferCodeExpiresAt(String time) {
    return 'Este código expira a las $time';
  }

  @override
  String transferPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos no cupieron en la transferencia y se quedan en este dispositivo.',
      one: '1 foto no cupo en la transferencia y se queda en este dispositivo.',
    );
    return '$_temp0 Para pasar todo con todas las fotos, no uses este código. Usa en su lugar Exportar Datos en Ajustes en este dispositivo e Importar Datos en el otro.';
  }

  @override
  String get transferPhotosLeftOutTitle => 'No caben todas las fotos';

  @override
  String transferPhotosLeftOutAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos no caben en una transferencia y se quedarían en este dispositivo.',
      one: '1 foto no cabe en una transferencia y se quedaría en este dispositivo.',
    );
    return '$_temp0 Un archivo de copia de seguridad incluye todas las fotos: cancela y luego usa Exportar Datos en Ajustes en este dispositivo e Importar Datos en el otro. Usa una opción o la otra. Una copia de seguridad importada después de una transferencia agrega cada receta por segunda vez.';
  }

  @override
  String get transferSendWithoutPhotos => 'Enviar sin ellas';

  @override
  String get transferSignInToSend => 'Inicia sesión para enviar tus recetas a otro dispositivo. El dispositivo que las recibe no necesita una cuenta.';

  @override
  String get transferComplete => '¡Transferencia completa!';

  @override
  String transferAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas ya estaban en este dispositivo y se dejaron como estaban.',
      one: '1 receta ya estaba en este dispositivo y se dejó como estaba.',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountSynced => 'Sesión iniciada desde el remitente';

  @override
  String get transferScanQr => 'Escanear Código QR';

  @override
  String get transferScanQrDesc => 'Apunta tu cámara al QR del otro dispositivo';

  @override
  String get transferEnterCode => 'Ingresar código de transferencia';

  @override
  String get transferWhatMoves => 'Lo que se transfiere:';

  @override
  String get transferMergeNote => 'Los datos existentes en este dispositivo se fusionarán. Los duplicados se omiten.';

  @override
  String get transferErrorTooLarge => 'Tu biblioteca es demasiado grande para enviarla en una sola transferencia. Usa Exportar Datos en Ajustes para crear un archivo de copia de seguridad, e Importar Datos en el otro dispositivo.';

  @override
  String get transferErrorOffline => 'No se pudo conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get transferErrorServer => 'El servidor no pudo completar la transferencia. Inténtalo de nuevo en un momento.';

  @override
  String get transferErrorCodeNotFound => 'No se encontró el código de transferencia. Revisa el código e inténtalo de nuevo.';

  @override
  String get transferErrorCodeExpired => 'Este código de transferencia expiró. Crea uno nuevo en el dispositivo que envía.';

  @override
  String get transferErrorCodeUsed => 'Este código de transferencia ya se usó. Si la transferencia no terminó, crea un código nuevo en el dispositivo que envía. Nada se importará dos veces.';

  @override
  String get transferErrorSyncRunning => 'Hay una sincronización en curso. Inténtalo de nuevo en un momento.';

  @override
  String get transferErrorUnreadable => 'No se pudo leer esta transferencia. Crea un código nuevo en el dispositivo que envía.';

  @override
  String get transferErrorNotSaved => 'La transferencia llegó, pero no se pudo guardar. No se cambió nada en este dispositivo. Inténtalo de nuevo con el mismo código.';

  @override
  String get transferPointCamera => 'Apunta al código QR del dispositivo emisor';

  @override
  String get labelPrepMin => 'Preparación (min)';

  @override
  String get labelCookMin => 'Cocción (min)';

  @override
  String get labelTotalCal => 'Cal totales';

  @override
  String get labelCalPerServing => 'Cal/porción';

  @override
  String get tooltipViewSize => 'Tamaño de vista';

  @override
  String get pantryClearTitle => '¿Vaciar despensa?';

  @override
  String get pantryAddHint => 'Agregar artículo a la despensa...';

  @override
  String get pantryAddStaples => 'Agregar todos los básicos';

  @override
  String get pantrySearchHint => 'Buscar en despensa...';

  @override
  String get settingsRecipesShopping => 'Recetas y Compras';

  @override
  String get settingsAdvanced => 'Ajustes Avanzados';

  @override
  String get settingsAdvancedSubtitle => 'Etiquetas, platos, categorías y más';

  @override
  String get settingsRestoreDefaults => 'Restaurar recetas predeterminadas';

  @override
  String get settingsRestoreDefaultsSubtitle => 'Vuelve a agregar las 10 recetas iniciales';

  @override
  String get settingsRestoreDefaultsConfirm => '¿Agregar 10 recetas iniciales a tu recetario? Las recetas que ya tienes no se verán afectadas.';

  @override
  String get settingsDeleteData => 'Eliminar Datos';

  @override
  String get settingsDeleteDataSubtitle => 'Borrar datos de la app o la nube';

  @override
  String get settingsUpgradeSubtitle => 'Sincronización en la nube, fotos y más';

  @override
  String get settingsTextSizeSubtitle => 'Ajusta el tamaño del texto en toda la app';

  @override
  String get settingsGoogleOrApple => 'Google o Apple';

  @override
  String get alwaysVisible => 'Siempre visible';

  @override
  String get chartNumbers => 'Números';

  @override
  String get chartDonut => 'Dona';

  @override
  String get chartBars => 'Barras';

  @override
  String get unitKcal => 'kcal';

  @override
  String get nutritionCustomScale => 'Escala Personalizada';

  @override
  String get nutritionScaleLabel => 'Multiplicador de escala';

  @override
  String get nutritionScaleHint => 'ej. 0.5, 1.5, 3.0';

  @override
  String get nutritionSet => 'Establecer';

  @override
  String get nutritionApplyRecalculate => 'Aplicar y Recalcular';

  @override
  String get calAbbrev => 'Cal';

  @override
  String get nutritionServingSizeHint => 'ej., 1 taza, 100g';

  @override
  String get shoppingExportList => 'Exportar lista';

  @override
  String get shoppingExportListSubtitle => 'Compartir como archivo de texto o respaldo';

  @override
  String get shoppingImportList => 'Importar lista';

  @override
  String get shoppingImportListSubtitle => 'Agregar artículos desde un archivo, foto o texto';

  @override
  String get shoppingScanBarcodeSubtitle => 'Buscar un producto para agregar';

  @override
  String get exportBackupFile => 'Archivo de respaldo';

  @override
  String get exportBackupFileSubtitle => 'Para transferir a otro dispositivo o app';

  @override
  String get exportFormattedList => 'Lista formateada';

  @override
  String get exportFormattedListSubtitle => 'Con casillas, ideal para apps de notas';

  @override
  String get exportPlainText => 'Texto plano';

  @override
  String get exportPlainTextSubtitle => 'Lista simple, para pegar en cualquier lugar';

  @override
  String get importFromBackupFile => 'Desde archivo de respaldo';

  @override
  String get importFromBackupSubtitle => 'Importar un respaldo de Recipe Spellbook';

  @override
  String get importFromTextShoppingSubtitle => 'Pega o escribe una lista de artículos';

  @override
  String get importFromPhotoOcrSubtitle => 'Escaneo OCR de una lista escrita a mano o impresa';

  @override
  String get importFromPhotoGallerySubtitle => 'Toma una foto o elige de la galería';

  @override
  String get shoppingSendToStore => 'Enviar a la tienda';

  @override
  String get shoppingSendToCart => 'Enviar al carrito';

  @override
  String get shoppingCopyToClipboard => 'Copiar lista al portapapeles';

  @override
  String get shoppingGoToCart => 'Ir al carrito';

  @override
  String get shoppingAddItems => 'Agregar artículos';

  @override
  String get shoppingAddItemHintLong => 'ej. 2 tazas de harina, pechuga de pollo...';

  @override
  String get importReviewItems => 'Revisar artículos';

  @override
  String get importNoItemsDetected => 'No se detectaron artículos';

  @override
  String get mealPlanDate => 'Fecha';

  @override
  String get mealPlanThisWeekend => 'Este Fin de Semana';

  @override
  String get menuKitchenBuddy => 'Kitchen Buddy';

  @override
  String get menuTools => 'Herramientas';

  @override
  String get menuSupport => 'Soporte';

  @override
  String get menuHowCanWeHelp => '¿Cómo podemos ayudarte?';

  @override
  String get menuGetInTouch => 'Contáctanos o consulta nuestras guías.';

  @override
  String get menuVisitWebsite => 'Visitar nuestro Sitio Web';

  @override
  String get feedbackTitleLabel => 'Título';

  @override
  String get feedbackDetailsLabel => 'Detalles';

  @override
  String get feedbackDescriptionLabel => 'Descripción';

  @override
  String get menuSigningIn => 'Iniciando sesión…';

  @override
  String get menuSignInSync => 'Inicia sesión para sincronizar y respaldar';

  @override
  String get tagsSave => 'Guardar Etiquetas';

  @override
  String get recipeFieldCategories => 'Categorías';

  @override
  String get selectCategories => 'Seleccionar categorías';

  @override
  String get searchOrCreateNew => 'Buscar o crear nueva...';

  @override
  String get noMatchesFound => 'No se encontraron coincidencias';

  @override
  String get taxonomyAddCategoryNew => 'Agregar como nueva categoría';

  @override
  String get ingredientSubstitutionsTitle => 'Sustituciones de Ingredientes';

  @override
  String get ingredientSubstitutionsSearch => 'Buscar un ingrediente...';

  @override
  String get ingredientSubstitutionsSearchAll => 'Buscar todas las sustituciones';

  @override
  String get ingredientName => 'Nombre del Ingrediente';

  @override
  String get ingredientNameHint => 'ej. cúrcuma, tahini, miso';

  @override
  String get ingredientBulkHint => 'Ingresa un ingrediente por línea:\n\n2 tazas de harina\n1 cdta de sal\n3 huevos';

  @override
  String get viewPlans => 'Ver Planes';

  @override
  String get renewsLabel => 'Se renueva';

  @override
  String get upgradeToProUnlock => 'Mejora a Pro para desbloquear';

  @override
  String get kitchenBuddyTitle => 'Kitchen Buddy';

  @override
  String get kitchenBuddyCloset => 'Armario';

  @override
  String get kitchenBuddyShop => 'Tienda';

  @override
  String get kitchenBuddyAchievements => 'Logros';

  @override
  String kitchenBuddyStreakDays(int count) {
    return 'Días seguidos: $count';
  }

  @override
  String get kitchenBuddyClosetEmpty => '¡Aún no tienes artículos! Visita la Tienda para empezar.';

  @override
  String get kitchenBuddyShopOwnEverything => '¡Ya lo tienes todo!';

  @override
  String get kitchenBuddyShopCheckBack => 'Vuelve cuando se agreguen artículos nuevos.';

  @override
  String kitchenBuddyConfirmPurchase(String itemName) {
    return '¿Comprar $itemName?';
  }

  @override
  String kitchenBuddyCostSummary(int price) {
    return 'Esto cuesta 🪙 $price Spice Coins.';
  }

  @override
  String get kitchenBuddyBuy => 'Comprar';

  @override
  String kitchenBuddyPurchaseSuccess(String itemName) {
    return '¡Compraste $itemName!';
  }

  @override
  String get kitchenBuddyNotEnoughCoins => 'No tienes suficientes monedas';

  @override
  String kitchenBuddyRequires(String achievementName) {
    return 'Requiere: $achievementName';
  }

  @override
  String get kitchenBuddyNamingTitle => 'Ponle nombre a tu compañero';

  @override
  String get kitchenBuddyIntroTitle => '¡Conoce a tu Kitchen Buddy!';

  @override
  String get kitchenBuddyIntroDescription => 'Este pequeño chef será tu compañero en la cocina.\n¡Cocina recetas y gana monedas para vestirlo!';

  @override
  String get kitchenBuddyNameLabel => 'Nombre del compañero';

  @override
  String get kitchenBuddyNameHint => 'Escribe un nombre...';

  @override
  String get kitchenBuddyCreate => 'Crear compañero';

  @override
  String get settingsNoMatchingSettings => 'No hay ajustes que coincidan';

  @override
  String get settingsSearchHint => 'Buscar ajustes...';

  @override
  String get textSizeSmall => 'Pequeño';

  @override
  String get textSizeDefault => 'Predeterminado';

  @override
  String get textSizeMedium => 'Mediano';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeExtraLarge => 'Extra Grande';

  @override
  String get resetDataClearedDesc => 'Todos los datos se han borrado correctamente.\n\n¿Te gustaría importar las 10 recetas iniciales predeterminadas?';

  @override
  String get yesImport => 'Sí, importar';

  @override
  String get importingDefaultRecipes => 'Importando recetas predeterminadas...';

  @override
  String get checking => 'Verificando...';

  @override
  String get connectedTapToManage => 'Conectado • Toca para gestionar';

  @override
  String get notConnected => 'No conectado';

  @override
  String get tapToSignIn => 'Toca para iniciar sesión';

  @override
  String get noneSelected => 'Ninguno Seleccionado';

  @override
  String get partialBackup => 'Respaldo Parcial';

  @override
  String get settingsShopping => 'Compras y Planificación';

  @override
  String get settingsManage => 'Gestionar';

  @override
  String get manageTags => 'Gestionar Etiquetas';

  @override
  String tagsApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'etiquetas aplicadas',
      one: 'etiqueta aplicada',
    );
    return '$count $_temp0';
  }

  @override
  String tagsEditTitle(String name) {
    return 'Editar \"$name\"';
  }

  @override
  String get tagsEditComingSoon => '¡Edición de etiquetas próximamente!';

  @override
  String tagsRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '$count $_temp0';
  }

  @override
  String get communityMyPublications => 'Mis Publicaciones';

  @override
  String get communitySearchCookbooks => 'Buscar recetarios...';

  @override
  String get communitySortRecent => 'Recientes';

  @override
  String get communitySortPopular => 'Populares';

  @override
  String get communitySortMostDownloaded => 'Más Descargados';

  @override
  String communityNoResultsFor(String query) {
    return 'Sin resultados para \"$query\"';
  }

  @override
  String get communityNoCookbooksYet => 'Aún no hay recetarios';

  @override
  String get communityClearSearch => 'Limpiar búsqueda';

  @override
  String get communityPublish => 'Publicar';

  @override
  String communityByPublisher(String name) {
    return 'por $name';
  }

  @override
  String communityRecipeCount(int count) {
    return '$count recetas';
  }

  @override
  String get communityPublishCookbook => 'Publicar Recetario';

  @override
  String get communitySignInToPublish => 'Inicia sesión para publicar';

  @override
  String get communitySignInToPublishMessage => 'Necesitas una cuenta para compartir recetarios con la comunidad.';

  @override
  String get communityGoToSettings => 'Ir a Ajustes';

  @override
  String get communityNoCookbooksToPublish => 'No hay recetarios para publicar';

  @override
  String get communityPublishInfo => 'Los recetarios necesitan al menos 5 recetas para publicarse. Tus recetas se compartirán como una instantánea, las actualizaciones no se sincronizarán.';

  @override
  String get communitySelectCookbook => 'Selecciona un recetario para publicar';

  @override
  String communityNeedMinRecipes(int count) {
    return 'Se necesitan al menos 5 recetas para publicar (tiene $count)';
  }

  @override
  String get communityPublishConfirmTitle => '¿Publicar en la Comunidad?';

  @override
  String communityPublishConfirmMessage(String name, int count) {
    return 'Esto compartirá \"$name\" ($count recetas) públicamente. Cualquiera podrá verlo y descargarlo.\n\nPuedes despublicarlo en cualquier momento.';
  }

  @override
  String communityPublishSuccess(String name) {
    return '¡\"$name\" publicado en la comunidad!';
  }

  @override
  String get communityPublishFailed => 'Error al publicar';

  @override
  String communityRecipeCountNeedMore(int count) {
    return '$count recetas (se necesitan 5+)';
  }

  @override
  String get communityNoPublicationsYet => 'Aún no hay publicaciones';

  @override
  String get communityNoPublicationsMessage => 'Publica un recetario para compartirlo con la comunidad.';

  @override
  String get communityUnpublish => 'Despublicar';

  @override
  String get communityUnpublishConfirmTitle => '¿Despublicar?';

  @override
  String communityUnpublishConfirmMessage(String title) {
    return '¿Eliminar \"$title\" de la comunidad? Las personas que ya lo descargaron conservarán su copia.';
  }

  @override
  String communityUnpublishSuccess(String title) {
    return '\"$title\" despublicado';
  }

  @override
  String get communityUnpublishFailed => 'Error al despublicar';

  @override
  String get communityRemovedByModeration => 'Eliminado por moderación';

  @override
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo) {
    return '$recipeCount recetas, $downloadCount descargas, $timeAgo';
  }

  @override
  String get communityPublicationNotFound => 'Publicación no encontrada';

  @override
  String get communityReport => 'Reportar';

  @override
  String get communityReportTitle => 'Reportar este recetario';

  @override
  String get communityReportSpam => 'Spam o baja calidad';

  @override
  String get communityReportInappropriate => 'Contenido inapropiado';

  @override
  String get communityReportStolen => 'Recetas robadas / copiadas';

  @override
  String get communityReportOther => 'Otro';

  @override
  String get communityReportSuccess => 'Reporte enviado. ¡Gracias!';

  @override
  String get communitySignInToReport => 'Inicia sesión para reportar contenido';

  @override
  String get communityDownloadFailed => 'Error al descargar';

  @override
  String communityDownloadSuccess(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas añadidas',
      one: 'receta añadida',
    );
    return '¡\"$title\" descargado, $count $_temp0!';
  }

  @override
  String communityDownloadFailedError(String error) {
    return 'Error al descargar: $error';
  }

  @override
  String communityDownloadCount(int count) {
    return '$count descargas';
  }

  @override
  String get communityDownloading => 'Descargando...';

  @override
  String get communityDownloadToMyCookbooks => 'Descargar a Mis Recetarios';

  @override
  String communityPrepTime(int minutes) {
    return '$minutes min de prep.';
  }

  @override
  String communityCookTime(int minutes) {
    return '${minutes}m cocción';
  }

  @override
  String communityServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porciones',
      one: 'porción',
    );
    return '$count $_temp0';
  }

  @override
  String communityIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingredientes',
      one: 'ingrediente',
    );
    return '$count $_temp0';
  }

  @override
  String get deleteRecipesTrashMessage => 'Las recetas se moverán a la papelera. Puedes restaurarlas después.';

  @override
  String get hintTitleExample => 'ej., Tarta de Manzana de la Abuela';

  @override
  String get hintDescription => 'Una breve descripción de la receta';

  @override
  String get hintServingsExample => 'ej., 4';

  @override
  String get prepMin => 'Preparación (min)';

  @override
  String get cookMin => 'Cocción (min)';

  @override
  String get hintNotes => 'Consejos, variaciones, instrucciones de almacenamiento...';

  @override
  String get pinchToZoomCropped => 'Pellizca para acercar. Se guardará el área recortada';

  @override
  String get pinchToZoomOrUseAsIs => 'Pellizca para acercar y recortar. O usa tal cual';

  @override
  String get savingLabel => 'Guardando...';

  @override
  String get emptyHeader => '(encabezado vacío)';

  @override
  String get emptyIngredient => '(ingrediente vacío)';

  @override
  String get recipeUpdated => '¡Receta actualizada!';

  @override
  String get nutritionLessInfo => 'Menos información';

  @override
  String get nutritionMoreInfo => 'Más información';

  @override
  String scaleOriginal(String servings) {
    return 'Original: $servings';
  }

  @override
  String get scaleAdjustQuantities => 'Ajustar cantidades de ingredientes';

  @override
  String get scaleOriginalLabel => '1x (Original)';

  @override
  String get stepWillBeRemoved => 'Este paso se eliminará permanentemente.';

  @override
  String stepsWillBeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Estos $count pasos se eliminarán',
      one: 'Este paso se eliminará',
    );
    return '$_temp0 permanentemente.';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String get instructionsNoSteps => 'Aún no hay instrucciones';

  @override
  String get instructionsAddStepsGuide => 'Agrega pasos para guiar la receta';

  @override
  String get pinchToZoomPreview => 'Pellizca para acercar. Así se verá tu foto';

  @override
  String ingredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredientes',
      one: '1 ingrediente',
    );
    return '$_temp0';
  }

  @override
  String get ingredientPerLineHint => 'Ingresa un ingrediente por línea:\n\n2 tazas de harina\n1 cdta de sal\n3 huevos';

  @override
  String get ingredientTip => 'Consejo: Ingresa un ingrediente por línea. Presiona Enter después de cada ingrediente.';

  @override
  String get cookbookEditSubtitle => 'Renombrar, foto de portada';

  @override
  String get shareCookbookSubtitle => 'Enlace, familia o comunidad';

  @override
  String shareNamedCookbook(String name) {
    return 'Compartir \"$name\"';
  }

  @override
  String shareNamedList(String name) {
    return 'Compartir \"$name\"';
  }

  @override
  String get shareAsTextDescription => 'Enviar los elementos de la lista como texto';

  @override
  String get oneTimeLink => 'Enlace de un solo uso';

  @override
  String get oneTimeLinkDescription => 'Gratis • Expira en 24h • Cualquiera puede descargar';

  @override
  String get familyShare => 'Compartir en Familia';

  @override
  String get familyShareDescription => 'Sincronización en tiempo real con miembros de la familia';

  @override
  String get postToCommunity => 'Publicar en la Comunidad';

  @override
  String get postToCommunityDescription => 'Publica para que cualquiera lo descubra y descargue';

  @override
  String get signInToShare => 'Inicia sesión para crear enlaces de compartir';

  @override
  String get generatingLink => 'Generando enlace...';

  @override
  String get failedToCreateLink => 'Error al crear enlace';

  @override
  String get linkCreated => '¡Enlace Creado!';

  @override
  String get expiresIn24Hours => 'Expira en 24 horas';

  @override
  String get linkCopied => '¡Enlace copiado!';

  @override
  String unlockFeature(String feature) {
    return 'Desbloquear $feature';
  }

  @override
  String get notNow => 'Ahora no';

  @override
  String get upgradeButton => 'Mejorar';

  @override
  String publishMinRecipes(int count) {
    return 'Se necesitan al menos 10 recetas para publicar (tiene $count)';
  }

  @override
  String get publishConfirmTitle => '¿Publicar en la Comunidad?';

  @override
  String publishConfirmMessage(String name, int count) {
    return '\"$name\" ($count recetas) será visible públicamente. Cualquiera puede verlo y descargarlo.\n\nPuedes eliminarlo en cualquier momento desde Comunidad → Mis Publicaciones.';
  }

  @override
  String get publishButton => 'Publicar';

  @override
  String get selectCourse => 'Seleccionar Plato';

  @override
  String get selectCategory => 'Seleccionar Categoría';

  @override
  String get taxonomyNone => 'Ninguno';

  @override
  String createTaxonomy(String name) {
    return 'Crear \"$name\"';
  }

  @override
  String get addAsNewCourse => 'Agregar como nuevo plato';

  @override
  String get addAsNewCategory => 'Agregar como nueva categoría';

  @override
  String doneWithCount(int count) {
    return 'Hecho ($count)';
  }

  @override
  String get quickAccessEmptyAll => 'Aún no hay recetas de acceso rápido';

  @override
  String get quickAccessEmptyMealPlan => 'No hay comidas planificadas';

  @override
  String get quickAccessEmptyPinned => 'No hay recetas fijadas';

  @override
  String get quickAccessEmptyRecent => 'No hay recetas recientes';

  @override
  String get importingRecipe => 'Importando receta…';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get minutesPrepSuffix => ' min de prep.';

  @override
  String get minutesCookSuffix => 'm cocción';

  @override
  String couldNotOpenUrl(String url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get familyCodeCopied => '¡Código de invitación copiado!';

  @override
  String get familyCopyLink => 'Copiar Enlace';

  @override
  String get familyCreate => 'Crear Familia';

  @override
  String get familyCreateFailed => 'Error al crear familia';

  @override
  String get familyCreateTitle => 'Crear Familia';

  @override
  String get familyCreated => '¡Familia creada!';

  @override
  String get familyDelete => 'Eliminar Familia';

  @override
  String get familyDeleteConfirm => '¿Estás seguro de que quieres eliminar esta familia? Todos los miembros serán eliminados.';

  @override
  String get familyDeleted => 'Familia eliminada';

  @override
  String get familyEnterInviteCode => 'Ingresar código de invitación';

  @override
  String get familyInvite => 'Invitar Miembros';

  @override
  String get familyJoinAction => 'Unirse';

  @override
  String get familyJoinFailed => 'Error al unirse a la familia';

  @override
  String get familyJoinTitle => 'Unirse a Familia';

  @override
  String get familyJoinWithCode => 'Unirse con Código';

  @override
  String familyJoined(String familyName) {
    return '¡Te uniste a $familyName!';
  }

  @override
  String get familyLeave => 'Salir de la Familia';

  @override
  String get familyLeaveAction => 'Salir';

  @override
  String get familyLeaveConfirm => '¿Estás seguro de que quieres salir de esta familia?';

  @override
  String get familyLeft => 'Saliste de la familia';

  @override
  String get familyLinkCopied => '¡Enlace de invitación copiado!';

  @override
  String get familyManage => 'Gestionar tu familia';

  @override
  String familyMemberRemoved(String displayName) {
    return '$displayName eliminado';
  }

  @override
  String get familyMembers => 'Miembros';

  @override
  String familyMembersCount(int current, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'miembros',
      one: 'miembro',
    );
    return '$current de $max $_temp0';
  }

  @override
  String get familyNameHint => 'Nombre de la familia';

  @override
  String get familyNewCodeGenerated => 'Nuevo código de invitación generado';

  @override
  String get familyOwner => 'PROPIETARIO';

  @override
  String get familyRegenerateCode => 'Regenerar Código';

  @override
  String get familyRemoveMember => 'Eliminar Miembro';

  @override
  String familyRemoveMemberConfirm(String displayName) {
    return '¿Eliminar a $displayName de la familia?';
  }

  @override
  String get familyRename => 'Renombrar Familia';

  @override
  String familyShareMessage(String inviteCode, String shareLink) {
    return '¡Únete a mi familia en Recipe Spellbook! Código: $inviteCode o usa este enlace: $shareLink';
  }

  @override
  String get familyShareSubject => 'Únete a mi familia de Recipe Spellbook';

  @override
  String get familyShareUpgradeMessage => 'Mejora para compartir recetarios con miembros de la familia en tiempo real.';

  @override
  String get familySharing => 'Compartir en Familia';

  @override
  String get familySharingDescription => 'Comparte recetarios, listas de compras y planes de comidas con tu familia.';

  @override
  String get familySharingSubtitle => 'Compartir recetarios, listas y planes';

  @override
  String ingredientSubstitutesFor(String ingredientName) {
    return 'Sustitutos para $ingredientName';
  }

  @override
  String get ingredientSubstitutionsNoResults => 'No se encontraron sustituciones';

  @override
  String ingredientSubstitutionsNotFound(String ingredientName) {
    return 'No se encontraron sustituciones para $ingredientName';
  }

  @override
  String get ingredientSubstitutionsTryDifferent => 'Prueba con un ingrediente diferente';

  @override
  String get integrationsChecking => 'Verificando...';

  @override
  String get integrationsConnectedManage => 'Conectado. Toca para gestionar';

  @override
  String get integrationsNotConnected => 'No conectado';

  @override
  String get integrationsTapToSignIn => 'Toca para iniciar sesión';

  @override
  String get nutritionCalculateFromEdit => 'Calcular desde la pantalla de edición';

  @override
  String get nutritionCaloriesAlwaysShow => 'Mostrar siempre las calorías';

  @override
  String get nutritionChartStyle => 'Estilo de Gráfico';

  @override
  String get nutritionResetDefaults => 'Restablecer Valores Predeterminados';

  @override
  String get nutritionSettingsLink => 'Ajustes de nutrición';

  @override
  String get nutritionTapToCalculate => 'Toca para calcular nutrición';

  @override
  String get nutritionVisibleNutrients => 'Nutrientes Visibles';

  @override
  String pantryAddedStaples(int count) {
    return '$count básicos agregados a la despensa';
  }

  @override
  String get pantryClearAll => 'Borrar Todo';

  @override
  String get pantryClearMessage => '¿Eliminar todos los artículos de tu despensa?';

  @override
  String get pantryCommonStaples => 'Básicos Comunes';

  @override
  String get pantryEmpty => 'Tu despensa está vacía';

  @override
  String get pantryEmptySubtitle => 'Agrega artículos que siempre tengas a mano';

  @override
  String get pantryInfoMessage => 'Los artículos en tu despensa se excluirán de las listas de compras al agregar ingredientes de recetas.';

  @override
  String pantryItemCount(int count) {
    return '$count artículos';
  }

  @override
  String get mealPlanAddTitle => 'Añadir al plan de comidas';

  @override
  String get mealPlanMealLabel => 'Comida';

  @override
  String get mealPlanAdding => 'Añadiendo...';

  @override
  String mealPlanDateFormat(String weekday, String month, int day) {
    return '$weekday, $day de $month';
  }

  @override
  String get splashRecipe => 'Receta';

  @override
  String get splashSpellbook => 'Grimorio';

  @override
  String get splashTagline => 'Tu aventura culinaria te espera';

  @override
  String get servingSizeHint => 'ej., 1 taza, 100g';

  @override
  String get mainNutrients => 'Nutrientes principales';

  @override
  String get additionalNutrients => 'Nutrientes adicionales';

  @override
  String get onboardingWelcomeTo => 'Bienvenido a';

  @override
  String get onboardingAppName => 'Recipe Spellbook!';

  @override
  String get onboardingDescription => '10 recetas seleccionadas de todo el mundo para comenzar.';

  @override
  String get onboardingDeleteLater => 'Siempre puedes eliminarlas después.';

  @override
  String get onboardingAdding => 'Añadiendo...';

  @override
  String get onboardingAddStarter => 'Añadir recetas de inicio';

  @override
  String get onboardingBlankCookbook => 'Comenzar con un libro vacío';

  @override
  String get onboardingBlankConfirmTitle => '¿Empezar sin nada?';

  @override
  String get onboardingBlankConfirmBody => 'Siempre puedes agregar las recetas iniciales más tarde desde Ajustes.';

  @override
  String get onboardingBlankConfirmYes => 'Sí, empezar vacío';

  @override
  String get onboardingSpellbookAwaits => 'Tu libro de hechizos te espera';

  @override
  String get onboardingYourSpellbookAwaits => 'Tu libro de hechizos te espera...';

  @override
  String get onboardingSummoning => 'Invocando...';

  @override
  String get onboardingBlankSpellbook => 'Empezar con un libro de hechizos vacío';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get communitySearchHint => 'Buscar recetas y recetarios';

  @override
  String get badgeNewThisWeek => 'Nuevo esta semana';

  @override
  String bylineByAuthor(String author) {
    return 'de $author';
  }

  @override
  String countServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raciones',
      one: '1 ración',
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
      other: '$countString guardados',
      one: '1 guardado',
    );
    return '$_temp0';
  }

  @override
  String countPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String durationPrep(String duration) {
    return '$duration de preparación';
  }

  @override
  String durationCook(String duration) {
    return '$duration de cocción';
  }

  @override
  String get filterHasPhotosOnly => 'Solo con fotos';

  @override
  String get filterHasPhotosOnlySub => 'Ocultar recetas sin imagen';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'resultados',
      one: 'resultado',
    );
    return 'Mostrar $count $_temp0';
  }

  @override
  String get filterNoMatches => 'Sin coincidencias';

  @override
  String get previewSavedRecipe => 'Guardada';

  @override
  String cookbookDownloadAll(int count) {
    return 'Descargar las $count recetas';
  }

  @override
  String get cookbookChooseRecipes => 'Elegir recetas';

  @override
  String get cookbookInside => 'EN ESTE RECETARIO';

  @override
  String cookbookSize(String size) {
    return '$size MB';
  }

  @override
  String get publicationStateLive => 'Publicado';

  @override
  String get publicationStatePending => 'En revisión';

  @override
  String publicationUpdatedAgo(String relativeTime) {
    return 'Actualizado $relativeTime';
  }

  @override
  String get publicationPushUpdate => 'Publicar cambios';

  @override
  String get publicationChanged => 'Modificado';

  @override
  String publicationsChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetarios cambiaron desde que se publicaron',
      one: '1 recetario cambió desde que se publicó',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllChanged => 'Actualizar todos los modificados';

  @override
  String publicationsUpdateAllConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Actualizar $count recetarios?',
      one: '¿Actualizar 1 recetario?',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllTitle => 'Actualizando tus recetarios publicados';

  @override
  String publicationsUpdateAllChecking(int current, int total) {
    return 'Buscando cambios ($current/$total)';
  }

  @override
  String publicationsUpdateAllCurrent(int current, int total) {
    return 'Recetario $current de $total';
  }

  @override
  String get publicationsUpdateAllStop => 'Detener';

  @override
  String get publicationsUpdateAllStopping => 'Deteniendo...';

  @override
  String get publicationsUpdateAllDone => 'Actualización terminada';

  @override
  String get publicationsUpdateAllStopped => 'Actualización detenida';

  @override
  String publicationsUpdateAllUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizados',
      one: '1 actualizado',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ya estaban al día',
      one: '1 ya estaba al día',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNoSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no están vinculados a un recetario de este dispositivo. Actualízalos uno por uno con Publicar cambios.',
      one: '1 no está vinculado a un recetario de este dispositivo. Actualízalo por separado con Publicar cambios.',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count no se pudieron actualizar:',
      one: '1 no se pudo actualizar:',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNotRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count más no se actualizaron. Vuelve a usar Actualizar todos los modificados para terminar.',
      one: '1 más no se actualizó. Vuelve a usar Actualizar todos los modificados para terminar.',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllRateLimited => 'Comunidad está limitando las subidas en este momento. Intenta el resto más tarde.';

  @override
  String get publicationsUpdateAllNameNotSaved => 'Las recetas se actualizaron, pero el nuevo nombre no se guardó.';

  @override
  String get publicationsUpdateAllNothing => 'No hacía falta actualizar nada.';

  @override
  String get publicationNotRated => 'Sin valorar';

  @override
  String get publicationStatRecipes => 'recetas';

  @override
  String get publicationStatSaves => 'guardados';

  @override
  String get publicationStatRating => 'valoración';

  @override
  String unpublishConfirmTitle(String name) {
    return '¿Retirar $name?';
  }

  @override
  String get unpublishCancel => 'Mantener publicado';

  @override
  String get communityKindRecipe => 'Receta';

  @override
  String get communityKindCookbook => 'Recetario';

  @override
  String get preparationTitle => 'Preparación';

  @override
  String get settingsBrowseCommunity => 'Explorar Comunidad';

  @override
  String get settingsBrowseCommunitySubtitle => 'Descubrir recetarios públicos';

  @override
  String get settingsCommunity => 'Comunidad';

  @override
  String get settingsFamily => 'Familia';

  @override
  String get settingsIntegrations => 'Integraciones';

  @override
  String get settingsMyPublications => 'Mis Publicaciones';

  @override
  String get settingsMyPublicationsSubtitle => 'Gestionar tus recetarios publicados';

  @override
  String get settingsShoppingPlanning => 'Compras y Planificación';

  @override
  String shoppingAddCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos',
      one: 'artículo',
    );
    return 'Agregar $count $_temp0';
  }

  @override
  String get shoppingAddIngredient => 'Agregar Ingrediente';

  @override
  String shoppingAddedItemName(String name) {
    return '\"$name\" agregado';
  }

  @override
  String shoppingAddedNotFound(int added, int failed) {
    return '$added agregados, $failed no encontrados';
  }

  @override
  String shoppingAddingTo(String provider) {
    return 'Agregando a $provider…';
  }

  @override
  String get shoppingCamera => 'cámara';

  @override
  String shoppingCheckedItemsCount(int count) {
    return 'Artículos marcados ($count)';
  }

  @override
  String shoppingCouldNotAccessSource(String source) {
    return 'No se pudo acceder a $source';
  }

  @override
  String shoppingCountAdded(int count) {
    return '$count agregados';
  }

  @override
  String shoppingCreatingListOn(String provider) {
    return 'Creando lista en $provider…';
  }

  @override
  String shoppingCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'artículos',
      one: 'artículo',
    );
    return '$current de $total $_temp0';
  }

  @override
  String shoppingDeleteListConfirm(String name) {
    return '¿Estás seguro de que quieres eliminar \"$name\"?';
  }

  @override
  String shoppingErrorReadingImage(String error) {
    return 'Error al leer imagen: $error';
  }

  @override
  String shoppingExportFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String shoppingExportTitle(String name) {
    return 'Exportar \"$name\"';
  }

  @override
  String get shoppingFamilyShare => 'Compartir en Familia';

  @override
  String get shoppingFamilyShareSubtitle => 'Compartir lista con familia o enlace de un solo uso';

  @override
  String get shoppingFromPhoto => 'Desde foto';

  @override
  String get shoppingFromText => 'Desde texto';

  @override
  String get shoppingGallery => 'galería';

  @override
  String get shoppingImportItems => 'Importar artículos';

  @override
  String get shoppingImportShoppingList => 'Importar lista de compras';

  @override
  String get shoppingImportTextHint => '2 tazas de harina\npechuga de pollo\n1 lb de carne molida\nleche\n...';

  @override
  String get shoppingImportedList => 'Lista Importada';

  @override
  String get shoppingIngredientHint => 'ej., pechuga de pollo, aceite de oliva';

  @override
  String get shoppingIngredientName => 'Nombre del Ingrediente';

  @override
  String shoppingIngredientsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingredientes disponibles',
      one: 'ingrediente disponible',
    );
    return '$count $_temp0';
  }

  @override
  String shoppingItemsAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos agregados',
      one: 'artículo agregado',
    );
    return '$count $_temp0';
  }

  @override
  String get shoppingItemsAddedSuccess => '¡Artículos agregados!';

  @override
  String shoppingItemsCopiedToClipboard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos copiados',
      one: 'artículo copiado',
    );
    return '$count $_temp0 al portapapeles';
  }

  @override
  String shoppingItemsInCart(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos',
      one: 'artículo',
    );
    return '$count $_temp0 en tu carrito de $provider';
  }

  @override
  String shoppingItemsOnInstacartList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artículos',
      one: 'artículo',
    );
    return '$count $_temp0 en tu lista de Instacart';
  }

  @override
  String get shoppingJustAdded => 'Recién agregado';

  @override
  String shoppingListCopiedOpening(String name) {
    return '¡Lista copiada! Abriendo $name...';
  }

  @override
  String get shoppingListReady => '¡Lista de compras lista!';

  @override
  String shoppingNotFoundItems(String items) {
    return 'No encontrados: $items';
  }

  @override
  String get shoppingOneItemPerLine => 'Un artículo por línea';

  @override
  String get shoppingPartiallyAdded => 'Agregado parcialmente';

  @override
  String get shoppingProviderConnected => 'Conectado';

  @override
  String get shoppingRemoveFromList => 'Eliminar de la lista';

  @override
  String get shoppingStartTyping => 'Empieza a escribir para ver sugerencias';

  @override
  String get shoppingTapToAddToCart => 'Toca para agregar artículos directamente a tu carrito';

  @override
  String get shoppingTapToCreateShoppableList => 'Toca para crear una lista de compras';

  @override
  String get swipeToSwitch => 'Desliza para cambiar secciones';

  @override
  String get syncFailed => 'Error al sincronizar';

  @override
  String get syncPhotosStuck => 'Las fotos no se suben';

  @override
  String get syncPhotosStuckDetail => 'Tus recetas están sincronizadas, pero algunas fotos no se pueden subir ahora. Se volverá a intentar automáticamente.';

  @override
  String get syncHealthSharedPush => 'Tus cambios en recetarios compartidos aún no se han enviado. La próxima sincronización los enviará.';

  @override
  String get syncHealthSharedPull => 'No se pudieron actualizar los recetarios y listas compartidos. La próxima sincronización lo intentará de nuevo.';

  @override
  String get syncHealthPantry => 'La despensa no se sincronizó. La próxima sincronización lo intentará de nuevo.';

  @override
  String syncSuccess(int pushed, int pulled) {
    return 'Sincronizado: $pushed enviados, $pulled recibidos';
  }

  @override
  String get textSizePreview => 'Vista Previa';

  @override
  String get transferDeviceDesktop => 'escritorio';

  @override
  String get transferDeviceMobileApp => 'app móvil';

  @override
  String get transferDeviceThisDevice => 'este dispositivo';

  @override
  String transferExplanation(String currentDevice, String targetDevice) {
    return 'Mueve todas tus recetas, recetarios y planes de comidas de $currentDevice a tu $targetDevice. Esta es una copia única, no una sincronización.';
  }

  @override
  String transferImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos importados correctamente.',
      one: '$count elemento importado correctamente.',
      zero: 'No se importó nada nuevo.',
    );
    return '$_temp0';
  }

  @override
  String get transferOr => 'O';

  @override
  String transferReceiveOn(String device) {
    return 'Recibir en $device';
  }

  @override
  String transferSendFrom(String device) {
    return 'Enviar desde $device';
  }

  @override
  String transferSendSubtitle(String device) {
    return 'Genera un código para que tu $device lo reciba';
  }

  @override
  String get importGuidesTitle => 'Guías de Importación';

  @override
  String get importGuidesOpenInBrowser => 'Abrir guías en el navegador';

  @override
  String get importGuideHeroTitle => 'Trae tus recetas de cualquier lugar';

  @override
  String get importGuideHeroSubtitle => 'Toca cualquier guía a continuación para instrucciones paso a paso con capturas de pantalla.';

  @override
  String get importGuideQuickTipLabel => 'Consejo rápido';

  @override
  String get importGuideQuickTipText => '¿La forma más rápida? Copia cualquier enlace de receta y compártelo con Recipe Spellbook. Funciona desde casi cualquier app.';

  @override
  String get importGuideWebButton => 'Web';

  @override
  String get importGuideFollowInBrowser => 'Seguir en el navegador';

  @override
  String get importGuideTagPopular => 'Popular';

  @override
  String get importGuideTagEasiest => 'Más fácil';

  @override
  String get importGuideDifficultyEasy => 'Fácil';

  @override
  String get importGuideDifficultyMedium => 'Medio';

  @override
  String get importGuideTime15Sec => '15 seg';

  @override
  String get importGuideTime30Sec => '30 seg';

  @override
  String get importGuideTime1Min => '1 min';

  @override
  String get importGuideTime2To5Min => '2-5 min';

  @override
  String importGuideStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pasos',
      one: 'paso',
    );
    return '$count $_temp0';
  }

  @override
  String get importGuideCategorySocial => 'Redes Sociales';

  @override
  String get importGuideCategoryWebsites => 'Sitios Web';

  @override
  String get importGuideCategoryPhotos => 'Fotos y Archivos';

  @override
  String get importGuideCategoryOtherApps => 'Otras Apps de Recetas';

  @override
  String get importGuideCategoryAi => 'Importación IA';

  @override
  String get importGuideTagNew => 'Nuevo';

  @override
  String get importGuideScreenshotNeeded => 'Se necesita captura de pantalla';

  @override
  String get importGuideGifNeeded => 'Se necesita GIF';

  @override
  String get importGuideVideoNeeded => 'Se necesita video';

  @override
  String get importGuideInstagramTitle => 'Instagram';

  @override
  String get importGuideInstagramSubtitle => 'Importar desde Reels, publicaciones e historias';

  @override
  String get importGuideInstagramStep1Title => 'Encuentra una publicación o Reel de receta';

  @override
  String get importGuideInstagramStep1Desc => 'Abre Instagram y encuentra una receta que quieras guardar. Funciona con publicaciones del feed, Reels y carruseles.';

  @override
  String get importGuideInstagramStep2Title => 'Toca el botón de compartir';

  @override
  String get importGuideInstagramStep2Desc => 'Toca el ícono de avión de papel (compartir) debajo de la publicación.';

  @override
  String get importGuideInstagramStep3Title => 'Comparte a Recipe Spellbook';

  @override
  String get importGuideInstagramStep3Desc => 'Desliza la fila de apps y toca Recipe Spellbook. Si no lo ves, toca \"Más\" y búscalo en la lista.';

  @override
  String get importGuideInstagramStep3Tip => 'También puedes copiar el enlace, tocar + en la app y pegarlo.';

  @override
  String get importGuideInstagramStep4Title => 'Revisa la receta extraída';

  @override
  String get importGuideInstagramStep4Desc => 'Nuestra IA lee el pie de foto, hashtags y cualquier texto en la imagen para construir tu receta. Revisa ingredientes y pasos, luego guarda.';

  @override
  String get importGuideInstagramStep5Title => 'Elige un recetario y guarda';

  @override
  String get importGuideInstagramStep5Desc => 'Elige en qué recetario guardar, agrega etiquetas y toca Guardar. ¡Listo!';

  @override
  String get importGuideTiktokTitle => 'TikTok';

  @override
  String get importGuideTiktokSubtitle => 'Guarda recetas de videos de cocina';

  @override
  String get importGuideTiktokStep1Title => 'Encuentra un TikTok de receta';

  @override
  String get importGuideTiktokStep1Desc => 'Abre TikTok y encuentra un video de cocina que quieras guardar.';

  @override
  String get importGuideTiktokStep2Title => 'Toca la flecha de compartir';

  @override
  String get importGuideTiktokStep2Desc => 'Toca el ícono de flecha en el lado derecho del video.';

  @override
  String get importGuideTiktokStep3Title => 'Elige \"Copiar enlace\" o comparte directamente';

  @override
  String get importGuideTiktokStep3Desc => 'Toca \"Copiar enlace\" y pégalo en Recipe Spellbook, o busca Recipe Spellbook en las opciones de compartir.';

  @override
  String get importGuideTiktokStep3Tip => '\"Copiar enlace\" suele ser el método más confiable para TikTok.';

  @override
  String get importGuideTiktokStep4Title => 'Pega el enlace en Recipe Spellbook';

  @override
  String get importGuideTiktokStep4Desc => 'Abre Recipe Spellbook, toca +, elige \"Desde Sitio Web/Enlace\" y pega la URL de TikTok.';

  @override
  String get importGuideTiktokStep5Title => 'Revisa y guarda';

  @override
  String get importGuideTiktokStep5Desc => 'La IA extrae la receta de la descripción del video y los comentarios. Revisa y guarda en tu recetario.';

  @override
  String get importGuideYoutubeTitle => 'YouTube';

  @override
  String get importGuideYoutubeSubtitle => 'Importar desde canales de cocina y Shorts';

  @override
  String get importGuideYoutubeStep1Title => 'Encuentra un video de receta';

  @override
  String get importGuideYoutubeStep1Desc => 'Abre YouTube y encuentra un video de cocina. Funciona con videos normales, Shorts y repeticiones de transmisiones en vivo.';

  @override
  String get importGuideYoutubeStep2Title => 'Toca Compartir';

  @override
  String get importGuideYoutubeStep2Desc => 'Toca el botón Compartir debajo del título del video.';

  @override
  String get importGuideYoutubeStep3Title => 'Copia enlace o comparte a la app';

  @override
  String get importGuideYoutubeStep3Desc => 'Toca \"Copiar enlace\" o busca Recipe Spellbook en la hoja de compartir.';

  @override
  String get importGuideYoutubeStep3Tip => 'Muchos creadores de YouTube ponen la receta completa en la descripción del video, lo que hace que la extracción sea más precisa.';

  @override
  String get importGuideYoutubeStep4Title => 'Pega e importa';

  @override
  String get importGuideYoutubeStep4Desc => 'En Recipe Spellbook, toca + > \"Desde Sitio Web/Enlace\" y pega. La IA lee la descripción del video para obtener ingredientes y pasos.';

  @override
  String get importGuidePinterestTitle => 'Pinterest';

  @override
  String get importGuidePinterestSubtitle => 'Guarda recetas fijadas en tu recetario';

  @override
  String get importGuidePinterestStep1Title => 'Abre un pin de receta';

  @override
  String get importGuidePinterestStep1Desc => 'Toca un pin de receta para abrirlo. La mayoría de los pines enlazan al sitio web de la receta original.';

  @override
  String get importGuidePinterestStep2Title => 'Toca el enlace de origen';

  @override
  String get importGuidePinterestStep2Desc => 'Toca el enlace en la parte superior o inferior del pin para visitar la página de receta original.';

  @override
  String get importGuidePinterestStep2Tip => 'Si el pin no tiene enlace de origen, prueba el método de compartir a continuación.';

  @override
  String get importGuidePinterestStep3Title => 'Copia la URL del sitio web';

  @override
  String get importGuidePinterestStep3Desc => 'Una vez que el sitio web de la receta se abra en tu navegador, copia la URL de la barra de direcciones.';

  @override
  String get importGuidePinterestStep4Title => 'Importa en Recipe Spellbook';

  @override
  String get importGuidePinterestStep4Desc => 'Toca + > \"Desde Sitio Web/Enlace\", pega la URL y la receta se extrae automáticamente.';

  @override
  String get importGuideWebsiteTitle => 'Cualquier Sitio Web de Recetas';

  @override
  String get importGuideWebsiteSubtitle => 'AllRecipes, Food Network, BBC, blogs y más';

  @override
  String get importGuideWebsiteStep1Title => 'Abre la página de la receta';

  @override
  String get importGuideWebsiteStep1Desc => 'Navega a cualquier receta en sitios como AllRecipes, Food Network, BBC Good Food, Serious Eats, NYT Cooking o cualquier blog de comida.';

  @override
  String get importGuideWebsiteStep2Title => 'Copia la URL';

  @override
  String get importGuideWebsiteStep2Desc => 'Toca la barra de direcciones y copia la URL completa de la receta.';

  @override
  String get importGuideWebsiteStep3Title => 'Toca + en Recipe Spellbook';

  @override
  String get importGuideWebsiteStep3Desc => 'Abre la app y toca el botón + para empezar a agregar una nueva receta.';

  @override
  String get importGuideWebsiteStep4Title => 'Elige \"Desde Sitio Web/Enlace\"';

  @override
  String get importGuideWebsiteStep4Desc => 'Selecciona la opción de importar desde sitio web y pega tu URL copiada.';

  @override
  String get importGuideWebsiteStep5Title => 'Revisa y guarda';

  @override
  String get importGuideWebsiteStep5Desc => 'Revisa la receta extraída y toca Importar para guardarla en tu recetario.';

  @override
  String get importGuideWebsiteStep5Tip => 'Funciona con más de 10,000 sitios de recetas. Si la extracción falla, prueba el método \"Desde Texto\".';

  @override
  String get importGuidePhotoTitle => 'Foto / Cámara';

  @override
  String get importGuidePhotoSubtitle => 'Escanea recetas de libros, revistas o tarjetas escritas a mano';

  @override
  String get importGuidePhotoStep1Title => 'Fotografía la receta';

  @override
  String get importGuidePhotoStep1Desc => 'Toma una foto clara y bien iluminada de una receta de un libro de cocina, página de revista o tarjeta de receta escrita a mano. Asegúrate de que todo el texto sea legible.';

  @override
  String get importGuidePhotoStep1Tip => 'Para mejores resultados: usa buena iluminación, mantén firme y asegúrate de que toda la receta esté en el encuadre. Evita sombras.';

  @override
  String get importGuidePhotoStep2Title => 'Toca + y luego «Escanear una página o foto»';

  @override
  String get importGuidePhotoStep2Desc => 'Abre Recipe Spellbook, toca + y elige «Escanear una página o foto».';

  @override
  String get importGuidePhotoStep3Title => 'La IA escanea el texto';

  @override
  String get importGuidePhotoStep3Desc => 'La tecnología OCR lee el texto de tu foto y la IA separa inteligentemente el título, ingredientes e instrucciones.';

  @override
  String get importGuidePhotoStep4Title => 'Revisa y corrige errores';

  @override
  String get importGuidePhotoStep4Desc => 'Revisa la receta extraída. El OCR a veces confunde caracteres: \"1/2\" podría convertirse en \"1l2\". Corrige cualquier error y guarda.';

  @override
  String get importGuidePhotoStep4Tip => 'Las recetas escritas a mano también funcionan, pero el texto impreso da los mejores resultados.';

  @override
  String get importGuidePdfTitle => 'Documento PDF';

  @override
  String get importGuidePdfSubtitle => 'Importar desde libros de cocina PDF o descargas';

  @override
  String get importGuidePdfStep1Title => 'Ten un PDF de receta listo';

  @override
  String get importGuidePdfStep1Desc => 'Funciona con PDFs de recetas descargados, libros de cocina electrónicos, documentos escaneados o PDFs compartidos por correo.';

  @override
  String get importGuidePdfStep2Title => 'Toca + y luego «Importar un archivo»';

  @override
  String get importGuidePdfStep2Desc => 'Abre Recipe Spellbook, toca + y elige «Importar un archivo».';

  @override
  String get importGuidePdfStep3Title => 'Elige las recetas';

  @override
  String get importGuidePdfStep3Desc => 'Se muestran todas las recetas encontradas en el PDF. Desmarca las que no quieras.';

  @override
  String get importGuidePdfStep4Title => 'Revisa y guarda';

  @override
  String get importGuidePdfStep4Desc => 'La receta se extrae del PDF. Revisa los ingredientes y pasos, luego guarda en tu recetario.';

  @override
  String get importGuideTextTitle => 'Texto / Pegar';

  @override
  String get importGuideTextSubtitle => 'Pega una receta de mensajes, correo o notas';

  @override
  String get importGuideTextStep1Title => 'Copia el texto de la receta';

  @override
  String get importGuideTextStep1Desc => 'Copia el texto de la receta desde un mensaje de texto, correo, app de notas, WhatsApp o cualquier otro lugar.';

  @override
  String get importGuideTextStep2Title => 'Toca + y luego «Pegar el texto de la receta»';

  @override
  String get importGuideTextStep2Desc => 'Abre Recipe Spellbook, toca + y elige «Pegar el texto de la receta».';

  @override
  String get importGuideTextStep3Title => 'Pega tu receta';

  @override
  String get importGuideTextStep3Desc => 'Pega el texto copiado en el campo. La app lo separa en título, ingredientes y pasos.';

  @override
  String get importGuideTextStep3Tip => 'Funciona sin ningún formato. Los encabezados como Ingredientes y Preparación lo hacen más preciso.';

  @override
  String get importGuideTextStep4Title => 'Revisa y guarda';

  @override
  String get importGuideTextStep4Desc => 'Revisa la receta analizada, haz ajustes y guarda.';

  @override
  String get importGuideAiTitle => 'IA (ChatGPT, Claude, etc.)';

  @override
  String get importGuideAiSubtitle => 'Genera recetas con IA e impórtalas al instante';

  @override
  String get importGuideAiStep1Title => 'Abrir importación IA';

  @override
  String get importGuideAiStep1Desc => 'Toca + para añadir una receta y elige «IA (ChatGPT, Claude, etc.)».';

  @override
  String get importGuideAiStep2Title => 'Copiar el prompt';

  @override
  String get importGuideAiStep2Desc => 'Toca el botón de copiar prompt. Luego abre tu IA favorita, ChatGPT, Claude, Gemini u otra, y pega el prompt.';

  @override
  String get importGuideAiStep3Title => 'Copiar la respuesta de la IA';

  @override
  String get importGuideAiStep3Desc => 'La IA generará una receta en formato JSON. Copia toda la respuesta.';

  @override
  String get importGuideAiStep4Title => 'Pegar en Recipe Spellbook';

  @override
  String get importGuideAiStep4Desc => 'Vuelve a Recipe Spellbook, toca pegar y luego Vista previa para ver la receta procesada.';

  @override
  String get importGuideAiStep5Title => 'Vista previa e importación';

  @override
  String get importGuideAiStep5Desc => 'Verifica que todo se vea correcto y luego toca Importar para guardar la receta.';

  @override
  String get importGuideOtherAppsTitle => 'Otras Apps de Recetas';

  @override
  String get importGuideOtherAppsSubtitle => 'Cualquier app que pueda exportar sus recetas';

  @override
  String get importGuideOtherAppsStep1Title => 'Exporta desde tu app actual';

  @override
  String get importGuideOtherAppsStep1Desc => 'La mayoría de las apps de recetas permiten exportar a JSON, HTML o texto. Revisa su sección de Configuración > Exportar o Respaldo.';

  @override
  String get importGuideOtherAppsStep1Tip => 'JSON es lo que más conserva. HTML, PDF, Word y texto sin formato también sirven. Si tu app no exporta, copia el texto de una receta y usa «Pegar el texto de la receta».';

  @override
  String get importGuideOtherAppsStep2Title => 'Transfiere el archivo a tu dispositivo';

  @override
  String get importGuideOtherAppsStep2Desc => 'Guarda o transfiere el archivo exportado a tu teléfono usando correo, almacenamiento en la nube o un método de transferencia.';

  @override
  String get importGuideOtherAppsStep3Title => 'Importa desde Ajustes';

  @override
  String get importGuideOtherAppsStep3Desc => 'En Recipe Spellbook, toca +, elige «Importar un archivo» y selecciona el archivo exportado.';

  @override
  String get importGuideOtherAppsStep4Title => 'Revisa tus recetas';

  @override
  String get importGuideOtherAppsStep4Desc => 'Las recetas van al recetario que tienes abierto. Después puedes moverlas a otros.';

  @override
  String get importGuideDeviceTransferTitle => 'Transferencia de Dispositivo';

  @override
  String get importGuideDeviceTransferSubtitle => 'Copia tus recetas a un dispositivo nuevo con un código';

  @override
  String get importGuideDeviceTransferStep1Title => 'Abre Transferencia en el dispositivo ANTERIOR';

  @override
  String get importGuideDeviceTransferStep1Desc => 'En el dispositivo antiguo, inicia sesión, abre Ajustes, Transferir Datos, y elige «Este dispositivo tiene mis recetas».';

  @override
  String get importGuideDeviceTransferStep2Title => 'Obtén el código de transferencia';

  @override
  String get importGuideDeviceTransferStep2Desc => 'Aparece un código de 6 caracteres. Vale durante 15 minutos.';

  @override
  String get importGuideDeviceTransferStep3Title => 'Ingresa el código en el dispositivo NUEVO';

  @override
  String get importGuideDeviceTransferStep3Desc => 'En el dispositivo nuevo, abre Ajustes, Transferir Datos, elige «Este es el dispositivo nuevo» e introduce el código. Ahí no hace falta cuenta.';

  @override
  String get importGuideDeviceTransferStep4Title => '¡Recetas transferidas!';

  @override
  String get importGuideDeviceTransferStep4Desc => 'Todas tus recetas, recetarios, listas de compras y planes de comidas se transfieren al nuevo dispositivo.';

  @override
  String get importGuideDeviceTransferStep4Tip => '¿Tienes cuenta de pago? Solo inicia sesión en el nuevo dispositivo y todo se sincroniza automáticamente.';

  @override
  String get faqTitle => 'Preguntas frecuentes';

  @override
  String get faqHeroTitle => 'Preguntas frecuentes';

  @override
  String get faqHeroSubtitle => 'Encuentra respuestas y guías paso a paso para funciones comunes.';

  @override
  String get faqHowToGuides => 'Guías paso a paso';

  @override
  String get faqCommonQuestions => 'Preguntas frecuentes';

  @override
  String get faqSeeHowTo => 'Ver guía';

  @override
  String faqStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pasos',
      one: 'paso',
    );
    return '$count $_temp0';
  }

  @override
  String get faqAddHeadersTitle => 'Cómo agregar encabezados';

  @override
  String get faqAddHeadersSubtitle => 'Organiza los ingredientes y pasos en secciones';

  @override
  String get faqAddHeadersStep1Title => 'Abrir el editor de recetas';

  @override
  String get faqAddHeadersStep1Desc => 'Abre una receta y toca el icono de edición.';

  @override
  String get faqAddHeadersStep2Title => 'Agregar un encabezado';

  @override
  String get faqAddHeadersStep2Desc => 'Toca el botón \'Agregar encabezado\' para insertar un encabezado de sección.';

  @override
  String get faqAddHeadersStep3Title => 'Abrir el menú del encabezado';

  @override
  String get faqAddHeadersStep3Desc => 'Toca los tres puntos (⋮) junto al encabezado para más opciones.';

  @override
  String get faqAddHeadersStep4Title => 'Reordenar los encabezados';

  @override
  String get faqAddHeadersStep4Desc => 'Toca Orden para reorganizar. Arrastra el control ≡ para mover los encabezados.';

  @override
  String get faqAddHeadersStep4Tip => 'Puedes arrastrar los encabezados manteniendo presionado el control ≡ (dos líneas) en el lado izquierdo.';

  @override
  String get faqAddHeadersStep5Title => 'Guardar los cambios';

  @override
  String get faqAddHeadersStep5Desc => 'Toca el botón de guardar para conservar los nuevos encabezados.';

  @override
  String get faqAddHeadersStep6Title => '¡Listo!';

  @override
  String get faqAddHeadersStep6Desc => 'Tu receta ahora tiene secciones organizadas con encabezados.';

  @override
  String get faqAddSublinkedTitle => 'Cómo agregar recetas vinculadas';

  @override
  String get faqAddSublinkedSubtitle => 'Vincula recetas relacionadas para acceso rápido';

  @override
  String get faqAddSublinkedStep1Title => 'Abrir el editor de recetas';

  @override
  String get faqAddSublinkedStep1Desc => 'Abre una receta y toca el icono de edición.';

  @override
  String get faqAddSublinkedStep2Title => 'Abrir el menú';

  @override
  String get faqAddSublinkedStep2Desc => 'Toca los tres puntos (⋮) en la pantalla de edición.';

  @override
  String get faqAddSublinkedStep3Title => 'Toca Vincular receta';

  @override
  String get faqAddSublinkedStep3Desc => 'Selecciona \'Vincular receta\' del menú.';

  @override
  String get faqAddSublinkedStep4Title => 'Elegir una receta para vincular';

  @override
  String get faqAddSublinkedStep4Desc => 'Toca el icono de enlace junto a la receta que deseas conectar (ej., Masa de pizza).';

  @override
  String get faqAddSublinkedStep5Title => 'Guardar los cambios';

  @override
  String get faqAddSublinkedStep5Desc => 'Toca el icono de guardar para conservar la receta vinculada.';

  @override
  String get faqAddSublinkedStep6Title => '¡Listo!';

  @override
  String get faqAddSublinkedStep6Desc => 'La receta vinculada ahora aparece en tu receta, lista para tocar y ver.';

  @override
  String get faqWhatAreHeadersTitle => '¿Qué son los encabezados?';

  @override
  String get faqWhatAreHeadersSubtitle => 'Organiza las recetas en secciones';

  @override
  String get faqWhatAreHeadersAnswer => 'Los encabezados te permiten dividir los ingredientes y pasos de tu receta en secciones. Por ejemplo, puedes tener secciones separadas para \'Salsa\', \'Masa\' y \'Cobertura\' en una receta de pizza. Hacen que las recetas largas sean mucho más fáciles de seguir.';

  @override
  String get faqWhatAreSublinkedTitle => '¿Qué son las recetas vinculadas?';

  @override
  String get faqWhatAreSublinkedSubtitle => 'Conecta recetas relacionadas';

  @override
  String get faqWhatAreSublinkedAnswer => 'Las recetas vinculadas te permiten conectar recetas relacionadas. Por ejemplo, una receta de Pizza Margarita puede vincularse a tu receta de Masa de pizza. Al ver la receta principal, puedes tocar la receta vinculada para ir directamente a ella.';

  @override
  String get faqMacroCalcTitle => 'Cómo usar la Calculadora de Macros';

  @override
  String get faqMacroCalcSubtitle => 'Calcula calorías y macros automáticamente para cualquier receta';

  @override
  String get faqMacroCalcStep1Title => 'Abre una receta';

  @override
  String get faqMacroCalcStep1Desc => 'Abre cualquier receta y desplázate hasta la sección de Nutrición.';

  @override
  String get faqMacroCalcStep2Title => 'Toca para calcular';

  @override
  String get faqMacroCalcStep2Desc => 'Toca la sección de nutrición vacía para abrir la calculadora. Dice \"Toca para calcular\".';

  @override
  String get faqMacroCalcStep3Title => 'Análisis automático';

  @override
  String get faqMacroCalcStep3Desc => 'La calculadora relaciona automáticamente tus ingredientes con la base de datos de alimentos USDA y calcula calorías, proteínas, carbohidratos, grasas y más.';

  @override
  String get faqMacroCalcStep4Title => 'Introducir manualmente';

  @override
  String get faqMacroCalcStep4Desc => 'Toca \'Introducir manualmente\' para editar los valores nutricionales a mano si prefieres ingresar tus propios datos.';

  @override
  String get faqMacroCalcStep5Title => 'Revisar coincidencias de ingredientes';

  @override
  String get faqMacroCalcStep5Desc => 'Desplázate hacia abajo para ver cada ingrediente asociado a un alimento USDA. Las recetas vinculadas (como Masa de pizza) usan su propia información nutricional almacenada.';

  @override
  String get faqMacroCalcStep5Tip => '¿No sabes qué es una receta vinculada? ¡Consulta la sección \'¿Qué son las recetas vinculadas?\' en las FAQ!';

  @override
  String get faqMacroCalcStep6Title => 'Explorar la base de datos USDA';

  @override
  String get faqMacroCalcStep6Desc => 'Toca cualquier ingrediente para buscar una mejor coincidencia en la base de datos USDA.';

  @override
  String get faqMacroCalcStep7Title => 'Nutrición de recetas vinculadas';

  @override
  String get faqMacroCalcStep7Desc => 'Los ingredientes vinculados a otras recetas muestran los datos nutricionales de la receta vinculada. Puedes ajustar la escala.';

  @override
  String get faqMacroCalcStep8Title => 'Guarda tus resultados';

  @override
  String get faqMacroCalcStep8Desc => 'Toca Guardar para almacenar los datos nutricionales. Los macros aparecerán en tu receta con gráficos y desgloses detallados por porción.';

  @override
  String get faqMacroCalcStep9Title => 'Personalizar la visualización';

  @override
  String get faqMacroCalcStep9Desc => 'Ve a Ajustes > Visualización nutricional para elegir qué nutrientes mostrar y cómo se muestran los gráficos.';

  @override
  String get faqWhatIsMacroCalcTitle => '¿Qué es la Calculadora de Macros?';

  @override
  String get faqWhatIsMacroCalcSubtitle => 'Estimación nutricional automática para recetas';

  @override
  String get faqWhatIsMacroCalcAnswer => 'La Calculadora de Macros estima automáticamente el contenido nutricional de tus recetas comparando cada ingrediente con la base de datos de alimentos USDA. Calcula calorías, proteínas, carbohidratos, grasas, fibra, azúcar, sodio y más, todo por porción. La encuentras en la sección de Nutrición de cualquier receta.';

  @override
  String get faqImportFailedTitle => '¿Por qué falló mi importación?';

  @override
  String get faqImportFailedSubtitle => 'Razones comunes y soluciones';

  @override
  String get faqImportFailedAnswer => 'Las importaciones pueden fallar por varias razones:\n\n• El sitio web puede bloquear el acceso automático. Intenta copiar el texto de la receta y usar la importación de texto.\n• El enlace puede haber expirado o ser privado. Asegúrate de que sea un enlace público.\n• Algunos sitios usan formatos más difíciles de leer. Prueba la importación con IA como alternativa.\n• Revisa tu conexión a internet e inténtalo de nuevo.';

  @override
  String get faqDeviceTransferTitle => '¿Puedo importar desde otros dispositivos?';

  @override
  String get faqDeviceTransferSubtitle => 'Transfiere recetas entre teléfonos y tabletas';

  @override
  String get faqDeviceTransferAnswer => '¡Sí! Usa la función de Transferencia en Ajustes > Datos > Transferencia. Genera un código en tu dispositivo antiguo e introdúcelo en el nuevo. Todas tus recetas, libros de cocina e imágenes se transferirán.';

  @override
  String get themeFrost => 'Escarcha';

  @override
  String get themeEmber => 'Brasa';

  @override
  String get themeSpring => 'Primavera';

  @override
  String get themeAlchemist => 'Alquimista';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeCustom => 'Personalizado';

  @override
  String get communitySortTopRated => 'Mejor valorados';

  @override
  String get communityHasImages => 'Con imágenes';

  @override
  String get communityListView => 'Vista de lista';

  @override
  String get communityGridView => 'Vista de cuadrícula';

  @override
  String get communityDownloadOptions => 'Opciones de descarga';

  @override
  String communityDownloadWithImages(String size) {
    return 'Con imágenes ($size)';
  }

  @override
  String communityDownloadImagesIncluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'fotos incluidas',
      one: 'foto incluida',
    );
    return '$count $_temp0';
  }

  @override
  String get communityDownloadTextOnly => 'Solo texto';

  @override
  String get communityDownloadTextOnlySubtitle => 'Solo recetas, sin imágenes';

  @override
  String get communityTapToPreview => 'Toca una receta para previsualizarla';

  @override
  String communityImageCountLabel(int count) {
    return '$count fotos';
  }

  @override
  String get communityYourRating => 'Tu valoración';

  @override
  String get communityRateThis => 'Valora esto';

  @override
  String communityDownloadingImages(int current, int total) {
    return 'Descargando imágenes... ($current/$total)';
  }

  @override
  String get communityViewFullRecipe => 'Ver receta completa';

  @override
  String communityMoreIngredients(int count) {
    return '+ $count más';
  }

  @override
  String communityStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String get communityNotes => 'Notas';

  @override
  String get communityStatPrep => 'Preparación';

  @override
  String get communityStatCook => 'Cocción';

  @override
  String get communityStatTotal => 'Total';

  @override
  String get communityStatServings => 'Porciones';

  @override
  String communityStepDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get communityEditPublication => 'Editar publicación';

  @override
  String get communityEditDescription => 'Descripción';

  @override
  String get communityEditDescriptionHint => 'Añadir descripción...';

  @override
  String get communityEditTags => 'Etiquetas';

  @override
  String get communityEditSuccess => 'Publicación actualizada';

  @override
  String get communityEditFailed => 'Error al actualizar';

  @override
  String get communityNoRatingsYet => 'Sin valoraciones aún';

  @override
  String get communityStatusPublished => 'Publicado';

  @override
  String get communityStatusUnderReview => 'En revisión';

  @override
  String get communityStatusRemoved => 'Eliminado';

  @override
  String get communityUnderReview => 'Este libro de recetas está siendo revisado por nuestro equipo de moderación.';

  @override
  String get communityPublishPreparing => 'Preparando...';

  @override
  String communityPublishUploading(int current, int total) {
    return 'Subiendo imágenes ($current/$total)...';
  }

  @override
  String get communityPublishPublishing => 'Publicando...';

  @override
  String get communityPublishBackground => 'Puedes navegar mientras se publica.\nMantén la app abierta, cambiar de app puede causar fallos en la subida.';

  @override
  String get communityPublishDone => '¡Publicado!';

  @override
  String communityPublishImagesSkipped(int count) {
    return '$count imágenes no se pudieron subir (subida fallida o rechazada)';
  }

  @override
  String communityPublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'imágenes no se pudieron',
      one: 'imagen no se pudo',
    );
    return '$count $_temp0 subir';
  }

  @override
  String get communityConfigurePublication => 'Configurar publicación';

  @override
  String get communityPublishTitle => 'Título';

  @override
  String get communityPublishTitleHint => 'Título del libro';

  @override
  String get communityPublishDescription => 'Descripción';

  @override
  String get communityPublishDescriptionHint => 'Describe tu libro de recetas...';

  @override
  String get communityPublishTags => 'Etiquetas';

  @override
  String get communityPublishIncludeImages => 'Incluir imágenes';

  @override
  String get communityPublishIncludeImagesSubtitle => 'Subir fotos de recetas con el libro';

  @override
  String get communityPublishSummary => 'Resumen';

  @override
  String communityPublishRecipesSummary(int count) {
    return 'Se publicarán $count recetas';
  }

  @override
  String get communityPublishImagesWillUpload => 'Se subirán las imágenes';

  @override
  String get communityPublishTextOnlyNoImages => 'Solo texto, sin imágenes';

  @override
  String get communityPublishTryAgain => 'Intentar de nuevo';

  @override
  String communityPublishUploadInProgress(int current, int total) {
    return 'Subida en curso ($current/$total). Espera a que termine antes de publicar de nuevo.';
  }

  @override
  String get surpriseMeTitle => '¡Sorpréndeme!';

  @override
  String get surpriseMeSubtitle => '¿Qué debería cocinar?';

  @override
  String get hintNutritionCalculator => '¿Sabías? Toca el icono de nutrición para calcular automáticamente los valores nutricionales de cualquier receta.';

  @override
  String get hintCookingScreen => '¡Prueba el modo cocina! Toca \'Cocinar\' en cualquier receta para instrucciones paso a paso sin manos.';

  @override
  String get hintIngredientHeaders => 'Consejo: Escribe una línea que termine con \':\' en los ingredientes para crear un encabezado de sección.';

  @override
  String get hintImportMethods => '¡Importa recetas desde URLs, fotos, PDFs o incluso Instagram y TikTok!';

  @override
  String get hintMealPlanAutoFill => 'Arrastra recetas a tu planificador de comidas, o toca un día para elegir de tu colección.';

  @override
  String get hintRecipeScaling => 'Toca el número de porciones en cualquier receta para ajustar los ingredientes.';

  @override
  String get hintShoppingListGen => 'Añade ingredientes de recetas a tu lista de compras con un solo toque.';

  @override
  String get hintRecipeNotes => 'Añade notas personales a cualquier receta: consejos, modificaciones o recuerdos.';

  @override
  String get hintCookbookOrganization => 'Crea múltiples libros de cocina para organizar tus recetas por tema u ocasión.';

  @override
  String get hintTagSystem => 'Etiqueta recetas para filtrar fácilmente: crea etiquetas personalizadas como \'Rápido\', \'Favorito\', etc.';

  @override
  String get allergyMyAllergies => 'Mis Alergias';

  @override
  String get allergyDisabledTab => 'Desactivadas';

  @override
  String get allergyNoDisabledTitle => 'Sin advertencias desactivadas';

  @override
  String get allergyNoDisabledSubtitle => 'Cuando desactives las advertencias de alergia en las recetas, aparecerán aquí para que puedas restaurarlas.';

  @override
  String get allergyDisabledInfo => 'Estas recetas tienen las advertencias de alergia desactivadas. Toca para restaurar.';

  @override
  String trashRestoredMessage(String title) {
    return '\"$title\" restaurada';
  }

  @override
  String get nutrientCalories => 'Calorías';

  @override
  String get nutrientTotalFat => 'Grasa Total';

  @override
  String get nutrientSaturatedFat => 'Grasa Saturada';

  @override
  String get nutrientTransFat => 'Grasa Trans';

  @override
  String get nutrientMonounsaturatedFat => 'Grasa Monoinsaturada';

  @override
  String get nutrientPolyunsaturatedFat => 'Grasa Poliinsaturada';

  @override
  String get nutrientCarbohydrates => 'Carbohidratos';

  @override
  String get nutrientFiber => 'Fibra Dietética';

  @override
  String get nutrientSugars => 'Azúcares';

  @override
  String get nutrientProtein => 'Proteína';

  @override
  String get nutrientCholesterol => 'Colesterol';

  @override
  String get nutrientSodium => 'Sodio';

  @override
  String get nutrientPotassium => 'Potasio';

  @override
  String get nutrientCalcium => 'Calcio';

  @override
  String get nutrientIron => 'Hierro';

  @override
  String get nutrientMagnesium => 'Magnesio';

  @override
  String get nutrientPhosphorus => 'Fósforo';

  @override
  String get nutrientZinc => 'Zinc';

  @override
  String get nutrientCopper => 'Cobre';

  @override
  String get nutrientManganese => 'Manganeso';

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
  String get nutrientPantothenicAcidB5 => 'Ácido Pantoténico (B5)';

  @override
  String get nutrientVitaminB6 => 'Vitamina B6';

  @override
  String get nutrientVitaminB12 => 'Vitamina B12';

  @override
  String get nutrientFolate => 'Folato';

  @override
  String get nutrientCholine => 'Colina';

  @override
  String get nutrientCategoryMacronutrients => 'Macronutrientes';

  @override
  String get nutrientCategoryMinerals => 'Minerales';

  @override
  String get nutrientCategoryVitamins => 'Vitaminas';

  @override
  String get nutrientCarbs => 'Carbos';

  @override
  String get nutrientFat => 'Grasa';

  @override
  String nutritionKcalPerServing(int count) {
    return '$count kcal por porción';
  }

  @override
  String nutritionKcalTotal(int count) {
    return '$count kcal en total';
  }

  @override
  String get shareShoppingList => 'Compartir lista de compras';

  @override
  String get shareOneTimeLink => 'Enlace de un solo uso';

  @override
  String get shareOneTimeLinkSubtitle => 'Gratis • Expira en 24 h • Solo ver/descargar';

  @override
  String get shareGenerateLink => 'Generar enlace';

  @override
  String get shareFamilyShare => 'Compartir en familia';

  @override
  String get shareFamilySyncSubtitle => 'Sincronización en tiempo real, Permisos por miembro';

  @override
  String get shareFamilyCreateJoin => 'Crea o únete a una familia para compartir';

  @override
  String get shareFamilyUpgradeMessage => 'Actualiza a Cloud Sync para compartir recetarios y listas con tu familia en tiempo real.';

  @override
  String get shareFamilySignIn => 'Inicia sesión para usar el compartir en familia';

  @override
  String get shareFamilySetupInSettings => 'Crea o únete a una familia en Ajustes → Compartir en familia';

  @override
  String get shareSharedWith => 'Compartido con';

  @override
  String get shareRevoked => 'Compartido revocado';

  @override
  String get shareSignInRequired => 'Inicia sesión para crear enlaces para compartir';

  @override
  String get shareCreateFailed => 'Error al crear el enlace';

  @override
  String get shareNoFamilyMembers => 'No hay otros miembros de la familia para compartir';

  @override
  String get shareAddFamilyMembers => 'Agregar miembros de la familia';

  @override
  String get shareWith => 'Compartir con';

  @override
  String shareSharedWithMember(String name) {
    return 'Compartido con $name';
  }

  @override
  String get shareShareFailed => 'Error al compartir';

  @override
  String get shareLinkCopied => '¡Enlace copiado!';

  @override
  String shareLinkExpiresIn(int hours) {
    return 'Expira en $hours h';
  }

  @override
  String get shareRevoke => 'Revocar';

  @override
  String get shareUpgrade => 'Actualizar';

  @override
  String get sharePermReadOnly => 'Solo lectura';

  @override
  String get sharePermAddOnly => 'Solo agregar';

  @override
  String get sharePermFullEdit => 'Edición completa';

  @override
  String get sharePermFullAccess => 'Acceso completo';

  @override
  String get sharePermViewRecipes => 'Puede ver recetas';

  @override
  String get sharePermAddRecipes => 'Puede agregar nuevas recetas';

  @override
  String get sharePermEditRecipes => 'Puede editar cualquier receta';

  @override
  String get sharePermViewItems => 'Puede ver elementos';

  @override
  String get sharePermAddItems => 'Puede agregar elementos, editar propios';

  @override
  String get sharePermEditItems => 'Puede editar y eliminar elementos';

  @override
  String get shareUnknownMember => 'Desconocido';

  @override
  String get subscriptionTitle => 'Suscripción';

  @override
  String get subscriptionUpgradeToPro => 'Actualizar a Pro';

  @override
  String get subscriptionUnlockFeatures => 'Desbloquea sincronización en la nube, importación inteligente y más.';

  @override
  String get subscriptionViewPlans => 'Ver planes';

  @override
  String get subscriptionRestored => '¡Compras restauradas correctamente!';

  @override
  String get subscriptionNoPurchases => 'No se encontraron compras anteriores.';

  @override
  String subscriptionRestoreFailed(String error) {
    return 'Error al restaurar: $error';
  }

  @override
  String get subscriptionRestorePurchases => 'Restaurar compras';

  @override
  String subscriptionCancelledUntil(String date) {
    return 'Cancelada: acceso hasta $date';
  }

  @override
  String get subscriptionRenews => 'Se renueva';

  @override
  String get subscriptionPlan => 'Plan';

  @override
  String get subscriptionLifetime => 'De por vida: nunca expira';

  @override
  String get subscriptionManage => 'Gestionar suscripción';

  @override
  String get subscriptionUnknownDate => 'Desconocido';

  @override
  String get subscriptionUpgradeToUnlock => 'Actualiza a Pro para desbloquear';

  @override
  String get subscriptionProBadge => 'PRO';

  @override
  String get customThemeTitle => 'Tema personalizado';

  @override
  String get customThemeColors => 'Colores';

  @override
  String get customThemeBackground => 'Fondo';

  @override
  String get customThemeBackgroundDesc => 'Fondo de la app, scaffold';

  @override
  String get customThemePrimary => 'Primario';

  @override
  String get customThemePrimaryDesc => 'Botones, resaltados, barra de app';

  @override
  String get customThemeAccent => 'Acento';

  @override
  String get customThemeAccentDesc => 'FAB, interruptores, resaltados secundarios';

  @override
  String get customThemeStartFromPreset => 'Empezar desde un preset';

  @override
  String get customThemeLightMode => 'Claro';

  @override
  String get customThemeDarkMode => 'Oscuro';

  @override
  String customThemeLinkedOverlay(String mode) {
    return 'Los colores se generan automáticamente a partir de tu tema $mode';
  }

  @override
  String get customThemeUnlockButton => 'Personalizar colores';

  @override
  String customThemeLinkButton(String mode) {
    return 'Vincular a $mode';
  }

  @override
  String get customThemeLivePreview => 'Vista previa en vivo';

  @override
  String get settingsUserFallback => 'Usuario';

  @override
  String get settingsManageSection => 'Administrar';

  @override
  String get settingsExportNone => 'Ninguno seleccionado';

  @override
  String get settingsExportPartial => 'Copia parcial';

  @override
  String get settingsSystemLanguage => 'Sistema';

  @override
  String get tierFamily => 'FAMILIAR';

  @override
  String get tierCreator => 'CREATOR';

  @override
  String get tierFreeName => 'Gratis';

  @override
  String get tierPremiumName => 'Premium';

  @override
  String get tierCloudSyncName => 'Cloud Sync';

  @override
  String get tierCloudSyncFamilyName => 'Cloud Sync Familiar';

  @override
  String get tierCreatorName => 'Creator';

  @override
  String get nutritionEstimated => 'Valores estimados';

  @override
  String get nutritionTipMatch => 'Toca cualquier ingrediente para cambiar su correspondencia USDA';

  @override
  String get nutritionTipManual => 'Ingresa los valores nutricionales exactos si los conoces';

  @override
  String get nutritionTipSpecific => 'Elige tipos específicos (ej. \"harina de trigo\" en vez de solo \"harina\")';

  @override
  String get nutritionTipSaved => 'Tus correcciones se guardan para futuras recetas';

  @override
  String get nutritionGotIt => 'Entendido';

  @override
  String get nutritionScaleMultiplier => 'Multiplicador de escala';

  @override
  String get nutritionScaleHelper => '1,0 = receta completa';

  @override
  String nutritionOpenRecipe(String title) {
    return 'Abrir $title';
  }

  @override
  String get nutrientCal => 'Cal';

  @override
  String get nutrientSugar => 'Azúcar';

  @override
  String get appearanceCustomThemeRequiresPremium => 'El tema personalizado requiere Premium';

  @override
  String get appearancePremiumBadge => 'Premium';

  @override
  String get substitutionsAll => 'Todos';

  @override
  String substitutionsCount(int count, String category) {
    return '$count sustitutos • $category';
  }

  @override
  String get colorPickerTitle => 'Elige un color';

  @override
  String get colorPickerHex => 'Hex';

  @override
  String get colorPickerSelect => 'Seleccionar';

  @override
  String get scanSelectPages => 'Seleccionar múltiples páginas';

  @override
  String get scanNoTextPdf => 'No se encontró texto en el PDF. Intenta con un escaneo más claro o la opción de pegar texto.';

  @override
  String scanLittleTextPdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'caracteres',
      one: 'carácter',
    );
    return 'Se detectó muy poco texto en el PDF ($count $_temp0). El escaneo puede estar borroso. Intenta con un PDF de mejor calidad o usa la opción de pegar texto.';
  }

  @override
  String get scanNoRecipePdf => 'No se encontró ninguna receta en el PDF. Comprueba que las páginas muestren los ingredientes o los pasos, o pega el texto en su lugar.';

  @override
  String get scanNoTextImage => 'No se encontró texto en la imagen. Intenta tomar la foto con mejor iluminación o usa la opción de pegar texto.';

  @override
  String scanLittleTextImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'caracteres',
      one: 'carácter',
    );
    return 'Se detectó muy poco texto ($count $_temp0). Intenta con una foto más clara y mejor iluminación, o usa la opción de pegar texto.';
  }

  @override
  String get scanNoRecipeImage => 'No se encontró ninguna receta en la imagen. Comprueba que la foto muestre los ingredientes o los pasos, o pega el texto en su lugar.';

  @override
  String scanProgress(int current, int total) {
    return 'Escaneando página $current de $total...';
  }

  @override
  String get communityTagHint => 'Agregar etiqueta personalizada...';

  @override
  String get tagPickerOrganize => 'Las etiquetas te ayudan a organizar tus recetas';

  @override
  String get tagPickerLoadDefaults => 'Cargar etiquetas predeterminadas';

  @override
  String get tagPickerExampleHint => 'ej. Noche de cita';

  @override
  String drawerProTier(String tier) {
    return 'Pro, $tier';
  }

  @override
  String get accountStoreFallback => 'Tienda';

  @override
  String get communityUnpublishDialogTitle => 'Retirar este libro de recetas?';

  @override
  String get communityUnpublishDialogMessage => 'Se eliminará de la comunidad. Tus recetas no se verán afectadas.';

  @override
  String get communityPublishAnotherCookbook => '+ Publicar otro libro de recetas';

  @override
  String get communityShareMoreWithCommunity => 'Comparte más con la comunidad';

  @override
  String get communityUploading => 'Subiendo...';

  @override
  String get communityStatRecipes => 'recetas';

  @override
  String get communityStatDownloads => 'descargas';

  @override
  String get communityStatRating => 'valoración';

  @override
  String get communityRemovedByModerator => 'Este libro fue eliminado por un moderador.';

  @override
  String get communityBrowseRecipes => 'Recetas';

  @override
  String get communityBrowseCookbooks => 'Libros de recetas';

  @override
  String get communityNoRecipesYet => 'Aún no hay recetas de la comunidad';

  @override
  String get communityTryDifferentSearch => 'Prueba otro término de búsqueda o borra tus filtros';

  @override
  String get communityBeFirstToShare => '¡Sé el primero en compartir un libro de recetas con la comunidad!';

  @override
  String get communityPublishToShare => '¡Publica un libro de recetas para compartir tus recetas con todos!';

  @override
  String communityFromCookbook(String name) {
    return 'de $name';
  }

  @override
  String communityIngredientsCount(int count) {
    return '$count ingredientes';
  }

  @override
  String communitySaveRecipeTo(String title) {
    return 'Guardar \"$title\" en...';
  }

  @override
  String get communityNewCookbook => 'Nuevo libro de recetas';

  @override
  String get communityExistingCookbook => 'Libro existente';

  @override
  String get communityAddToExistingCookbook => 'Añadir a uno de tus libros';

  @override
  String get communityChooseCookbook => 'Elegir libro';

  @override
  String get communityNoCookbooksYetSaveNew => 'Aún no tienes libros. Las recetas se guardarán en uno nuevo.';

  @override
  String get communityCreateCookbookFirstToSave => 'Crea un libro de recetas primero para guardar recetas';

  @override
  String get communitySaveTo => 'Guardar en:';

  @override
  String communitySaveRecipeCount(int count) {
    return 'Guardar $count recetas';
  }

  @override
  String get communityFailedToSaveRating => 'No se pudo guardar la valoración. Inténtalo de nuevo.';

  @override
  String get communityDownloadingCookbook => 'Descargando libro de recetas...';

  @override
  String get communitySavingRecipes => 'Guardando recetas...';

  @override
  String communityPartialDownloadSuccess(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas guardadas',
      one: 'receta guardada',
    );
    return '$count $_temp0 de \"$title\"';
  }

  @override
  String get communityCannotReportOwn => 'No puedes reportar tu propia publicación';

  @override
  String get communityEditCookbook => 'Editar libro de recetas';

  @override
  String get communityEditTitle => 'Título';

  @override
  String get communityEditDescriptionLabel => 'Descripción';

  @override
  String get communityEditTagsLabel => 'Etiquetas';

  @override
  String get communityCookbookUpdated => 'Libro de recetas actualizado';

  @override
  String get communityFailedToUpdate => 'Error al actualizar';

  @override
  String get communitySaveChanges => 'Guardar cambios';

  @override
  String get communityEditTooltip => 'Editar';

  @override
  String get communitySelectAllRecipes => 'Seleccionar todo';

  @override
  String get communityDeselectAllRecipes => 'Deseleccionar todo';

  @override
  String communitySelectedOfTotal(int selected, int total) {
    return '$selected de $total seleccionadas';
  }

  @override
  String communityDownloadRecipes(int count) {
    return 'Descargar $count recetas';
  }

  @override
  String get communityNotCurrentlyRated => 'Sin valoraciones aún';

  @override
  String get communityCannotRateOwnCookbook => 'No puedes valorar tu propio libro';

  @override
  String get communitySelectIndividualRecipes => 'Seleccionar recetas individuales';

  @override
  String communityWithImages(String size) {
    return '$size con imágenes';
  }

  @override
  String get communitySaveRecipe => 'Guardar receta';

  @override
  String get communityNoCookbooksYetCreate => 'Aún no tienes libros';

  @override
  String get communityCreateCookbookFirst => 'Crea un libro primero';

  @override
  String get communitySavingRecipe => 'Guardando receta...';

  @override
  String communityRecipeSaved(String title) {
    return '¡\"$title\" guardada!';
  }

  @override
  String communityFailedToSave(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String get communitySaveToMyCookbooks => 'Guardar en mis libros';

  @override
  String get communityViewCookbook => 'Ver libro de recetas';

  @override
  String get communityPublishInProgress => 'Publicación en curso, cancela la subida primero';

  @override
  String get communityUnknownError => 'Error desconocido';

  @override
  String get communityUploadCancelled => 'Subida cancelada';

  @override
  String get communityCancelUpload => 'Cancelar subida';

  @override
  String get communityCancelling => 'Cancelando...';

  @override
  String get communityPublishingFailed => 'Error al publicar';

  @override
  String communityTagsSummary(int count) {
    return '$count etiquetas';
  }

  @override
  String get creatorNotFound => 'Creador no encontrado';

  @override
  String creatorMemberSince(String date) {
    return 'Miembro desde $date';
  }

  @override
  String get creatorStatRecipes => 'Recetas';

  @override
  String get creatorStatCookbooks => 'Libros';

  @override
  String get creatorStatDownloads => 'Descargas';

  @override
  String get creatorStatAvgRating => 'Valoración media';

  @override
  String get creatorPublishedCookbooks => 'Libros publicados';

  @override
  String get creatorNoCookbooksYet => 'Aún no hay libros publicados';

  @override
  String creatorRecipesCount(int count) {
    return '$count recetas';
  }

  @override
  String get follow => 'Seguir';

  @override
  String get following => 'Siguiendo';

  @override
  String get unfollow => 'Dejar de seguir';

  @override
  String get followers => 'Seguidores';

  @override
  String get followingLabel => 'Siguiendo';

  @override
  String get cannotFollowSelf => 'No puedes seguirte a ti mismo';

  @override
  String get paywallUpgradeTitle => 'Mejora Recipe Spellbook';

  @override
  String get paywallSubtitle => 'Tus recetas en cada dispositivo.\nPara siempre.';

  @override
  String get paywallPremiumTitle => 'Premium';

  @override
  String get paywallFamilyTitle => 'Familiar';

  @override
  String get paywallPremiumFeature1 => 'Sincronización en la nube en todos los dispositivos';

  @override
  String get paywallPremiumFeature2 => 'Fotos paso a paso';

  @override
  String get paywallPremiumFeature3 => 'Copias de seguridad automáticas';

  @override
  String get paywallFamilyFeature1 => 'Todo lo de Premium';

  @override
  String get paywallFamilyFeature2 => 'Hasta 30 miembros de la familia sincronizados';

  @override
  String get paywallFamilyFeature3 => 'Libros de recetas y listas de compras compartidos';

  @override
  String paywallGetPlan(String planName, String planPrice) {
    return 'Obtener $planName: $planPrice';
  }

  @override
  String get paywallRestorePurchases => 'Restaurar compras';

  @override
  String get paywallCompleteYourPurchase => 'Completa tu compra';

  @override
  String get paywallCompleteMessage => 'Después de completar tu compra, pulsa \"Actualizar\" abajo para activarla.';

  @override
  String get paywallRefresh => 'Actualizar';

  @override
  String get paywallYoureAllSet => '¡Todo listo!';

  @override
  String get paywallPurchaseNotDetected => 'Aún no se detecta la compra. Intenta actualizar de nuevo.';

  @override
  String get paywallWebComingSoon => 'Compras web próximamente';

  @override
  String get paywallWebMessage => 'Mientras tanto, mejora en Android o iOS y se sincroniza en todos lados.';

  @override
  String get paywallFreeLabel => 'Gratis';

  @override
  String get paywallPremiumLabel => 'Premium';

  @override
  String get paywallFamilyLabel => 'Familiar';

  @override
  String get paywallUnlimitedRecipes => 'Recetas ilimitadas';

  @override
  String get paywallCloudSync => 'Sincronización en la nube';

  @override
  String get paywallFamilySharing => 'Compartir en familia';

  @override
  String get adminModerationPanel => 'Panel de moderación';

  @override
  String get adminPendingReview => 'Pendientes de revisión';

  @override
  String get adminPendingFlags => 'Reportes pendientes';

  @override
  String get adminPendingReports => 'Informes pendientes';

  @override
  String get adminUserReports => 'Informes de usuarios';

  @override
  String get adminAllClear => '¡Todo en orden!';

  @override
  String get adminNoPendingItems => 'No hay elementos pendientes de revisión.';

  @override
  String get adminFailedToApprove => 'Error al aprobar';

  @override
  String get adminFailedToRemove => 'Error al eliminar';

  @override
  String get adminFlagApproved => 'Reporte aprobado (publicación eliminada)';

  @override
  String get adminFailedToApproveFlag => 'Error al aprobar el reporte';

  @override
  String get adminFlagRejected => 'Reporte rechazado (publicación mantenida)';

  @override
  String get adminFailedToRejectFlag => 'Error al rechazar el reporte';

  @override
  String get adminContentRemovedResolved => 'Contenido eliminado e informe resuelto';

  @override
  String get adminReportDismissed => 'Informe descartado';

  @override
  String get adminFailedToResolveReport => 'Error al resolver el informe';

  @override
  String adminByPublisher(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Por $name, $count $_temp0';
  }

  @override
  String get adminApprove => 'Aprobar';

  @override
  String get adminRemove => 'Eliminar';

  @override
  String adminReportedBy(String name) {
    return 'Reportado por: $name';
  }

  @override
  String adminReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get adminRemoveContent => 'Eliminar contenido';

  @override
  String get adminDismissReport => 'Descartar informe';

  @override
  String get adminDismissFlag => 'Descartar reporte';

  @override
  String get accountProfileUpdated => 'Perfil actualizado';

  @override
  String get accountProfileUpdateFailed => 'Error al actualizar el perfil';

  @override
  String get accountProfilePictureUpdated => 'Foto de perfil actualizada';

  @override
  String get accountProfilePictureUpdateFailed => 'Error al actualizar la foto de perfil';

  @override
  String get accountFailedToUploadImage => 'Error al subir la imagen';

  @override
  String get accountDisplayNameHint => 'Nombre para mostrar';

  @override
  String get menuDrawerYourStuff => 'Tus cosas';

  @override
  String get menuDrawerOrganize => 'Organiza tus colecciones de recetas';

  @override
  String get menuDrawerImportSubtitle => 'Desde cualquier URL, foto o archivo';

  @override
  String get menuDrawerTransferSubtitle => 'Mueve recetas entre dispositivos';

  @override
  String get menuDrawerApp => 'App';

  @override
  String get menuDrawerSettingsSubtitle => 'Tema, idioma y preferencias';

  @override
  String get moreAddRecipes => 'Agregar recetas';

  @override
  String get moreSharing => 'Compartir y familia';

  @override
  String get moreScanProduct => 'Escanear el código de barras de un producto';

  @override
  String get moreScanProductSubtitle => 'Busca un producto envasado';

  @override
  String menuDrawerCouldNotOpenUrl(String url) {
    return 'No se pudo abrir $url';
  }

  @override
  String menuDrawerCouldNotOpenLink(String error) {
    return 'No se pudo abrir el enlace: $error';
  }

  @override
  String get menuDrawerCouldNotOpenEmail => 'No se pudo abrir el cliente de correo';

  @override
  String menuDrawerCouldNotOpenEmailError(String error) {
    return 'No se pudo abrir el correo: $error';
  }

  @override
  String get menuDrawerGuest => 'Invitado';

  @override
  String get menuDrawerCommunity => 'COMUNIDAD';

  @override
  String get menuDrawerPublishToBuildStats => 'Publica un libro de recetas para ver tus estadísticas aquí';

  @override
  String get menuDrawerRecipesUploaded => 'recetas\nsubidas';

  @override
  String get menuDrawerDownloads => 'descargas';

  @override
  String get menuDrawerRating => 'valoración';

  @override
  String get recipeListCopyToCookbook => 'Copiar a libro';

  @override
  String get recipeListMoveToCookbook => 'Mover a libro';

  @override
  String recipeListCopyingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Copiando $count $_temp0...';
  }

  @override
  String recipeListMovingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Moviendo $count $_temp0...';
  }

  @override
  String get recipeListCreateAnotherFirst => 'Crea otro libro primero';

  @override
  String get recipeListSortNewest => 'Más recientes';

  @override
  String get recipeListSortOldest => 'Más antiguas';

  @override
  String get recipeListSortRating => 'Valoración';

  @override
  String get recipeListSortQuickest => 'Más rápidas';

  @override
  String get recipeListSizeSmall => 'Pequeño';

  @override
  String get recipeListSizeMedium => 'Mediano';

  @override
  String get recipeListSizeLarge => 'Grande';

  @override
  String get recipeListPinned => 'Fijada';

  @override
  String get recipeListDeselectAll => 'Deseleccionar todo';

  @override
  String get recipeListSelectAll => 'Seleccionar todo';

  @override
  String get plannerPreviousWeek => 'Semana anterior';

  @override
  String get plannerNextWeek => 'Semana siguiente';

  @override
  String get plannerMoreOptions => 'Más opciones';

  @override
  String get homeScreenSwitchCookbook => 'Cambiar libro';

  @override
  String get homeScreenNewCookbook => 'Nuevo libro';

  @override
  String get shareViewerSharedRecipe => 'Receta compartida';

  @override
  String get shareViewerGoHome => 'Ir al inicio';

  @override
  String shareViewerSharedBy(String name) {
    return 'Compartido por $name';
  }

  @override
  String shareViewerExpires(String date) {
    return 'Expira: $date';
  }

  @override
  String get importIssues => 'Problemas de importación';

  @override
  String trashPermanentlyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '¿Eliminar permanentemente $count $_temp0? Esto no se puede deshacer.';
  }

  @override
  String trashDeletingRecipes(int count) {
    return 'Eliminando $count recetas...';
  }

  @override
  String get trashDeletingAllRecipes => 'Eliminando recetas...';

  @override
  String cookbooksError(String error) {
    return 'Error: $error';
  }

  @override
  String get cookbooksShareFromApp => 'Compartido desde Recipe Spellbook';

  @override
  String get cookbooksPublishFailed => 'Error al publicar';

  @override
  String get displayName => 'Nombre para mostrar';

  @override
  String get editDisplayName => 'Editar nombre';

  @override
  String get displayNameHelper => 'Se usa en tu perfil y en la comunidad.';

  @override
  String get saveName => 'Guardar nombre';

  @override
  String get nameContainsUnsupported => 'El nombre contiene caracteres no admitidos';

  @override
  String get nameTooShort => 'El nombre debe tener al menos 2 caracteres';

  @override
  String get communitySection => 'Comunidad';

  @override
  String get subscriptionSection => 'Suscripción';

  @override
  String get integrationsSection => 'INTEGRACIONES';

  @override
  String get dangerZoneSection => 'ZONA DE PELIGRO';

  @override
  String get unlockPremium => 'Desbloquear Premium';

  @override
  String get oneTimePurchaseDesc => 'Compra única, tuyo para siempre, sin suscripción';

  @override
  String get viewPlansPrice => 'Ver planes: \$6.99';

  @override
  String get premiumActive => 'Premium: activo';

  @override
  String get familyActive => 'Familiar: activo';

  @override
  String get cloudSyncEnabled => 'Sincronización en la nube activada';

  @override
  String get sharedWithMembers => 'Compartido con hasta 30 miembros';

  @override
  String get yourForever => 'tuyo para siempre';

  @override
  String get publishCookbookToStart => 'Publica un libro de recetas para empezar a ver tus estadísticas aquí';

  @override
  String get removePhoto => 'Eliminar foto';

  @override
  String get chooseFromLibrary => 'Elegir de la biblioteca';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta permanentemente?';

  @override
  String get deleteAccountWarning => 'Esto eliminará:\n· Todas tus recetas guardadas\n· Todos tus libros de recetas\n· Tus publicaciones de la comunidad\n· Todos los datos de la cuenta\n\nEsto no se puede deshacer.';

  @override
  String get typeDeleteToConfirmAccount => 'Escribe ELIMINAR para confirmar:';

  @override
  String get deleteForever => 'Eliminar para siempre';

  @override
  String nameCooldownMessage(String date) {
    return 'Puedes cambiar tu nombre de nuevo el $date';
  }

  @override
  String get reportAccount => 'Reportar esta cuenta';

  @override
  String get reportAccountTitle => '¿Por qué reportas esta cuenta?';

  @override
  String get reportSpam => 'Spam o cuenta falsa';

  @override
  String get reportInappropriate => 'Contenido inapropiado';

  @override
  String get reportStolen => 'Recetas robadas / derechos de autor';

  @override
  String get reportHarassment => 'Acoso';

  @override
  String get reportOther => 'Otro';

  @override
  String get submitReport => 'Enviar reporte';

  @override
  String get reportSubmitted => 'Gracias por tu reporte. Lo revisaremos pronto.';

  @override
  String get alreadyReportedRecently => 'Ya reportaste esta cuenta recientemente';

  @override
  String get cannotReportSelf => 'No puedes reportarte a ti mismo';

  @override
  String get pendingAccountReports => 'Reportes de cuentas';

  @override
  String get accountReportsResolved => 'Reporte de cuenta resuelto';

  @override
  String get accountReportDismissed => 'Reporte de cuenta descartado';

  @override
  String get communityTrending => 'TENDENCIAS';

  @override
  String get communitySearchTags => 'Buscar etiquetas...';

  @override
  String communityNoTagsFound(String query) {
    return 'No se encontraron etiquetas para \"$query\"';
  }

  @override
  String get communityConfirm => 'Confirmar';

  @override
  String get cravingCardTitle => '¿Qué se te antoja?';

  @override
  String get cravingCardSubtitle => 'Encuentra recetas que se adapten a tu ánimo';

  @override
  String get cravingStep1Title => '¿Qué te apetece?';

  @override
  String get cravingStep2Title => '¿Algo más específico?';

  @override
  String get cravingStep3Title => '¿Dónde buscamos?';

  @override
  String get cravingResultsTitle => 'Esto es lo que encontramos';

  @override
  String get cravingPickOneOrMore => 'Elige una o más';

  @override
  String get cravingMoodHint => 'Encontraremos algo que te encantará';

  @override
  String cravingCountSelected(int count) {
    return '$count seleccionadas';
  }

  @override
  String get cravingCategoryHint => 'Opcional, omítelo si te apetece cualquier cosa';

  @override
  String get cravingCategoryNarrowHint => 'Acota o salta adelante';

  @override
  String get cravingMoodSweet => 'Dulce';

  @override
  String get cravingMoodSavory => 'Salado';

  @override
  String get cravingMoodLight => 'Ligero';

  @override
  String get cravingMoodFilling => 'Contundente';

  @override
  String get cravingMoodQuick => 'Rápido';

  @override
  String get cravingMoodSpecial => 'Algo especial';

  @override
  String get cravingCatDessert => 'Postre';

  @override
  String get cravingCatPastry => 'Repostería';

  @override
  String get cravingCatBakedGoods => 'Horneados';

  @override
  String get cravingCatBreakfast => 'Desayuno';

  @override
  String get cravingCatDinner => 'Cena';

  @override
  String get cravingCatLunch => 'Almuerzo';

  @override
  String get cravingCatAppetizer => 'Entrada';

  @override
  String get cravingCatSoup => 'Sopa';

  @override
  String get cravingCatSauce => 'Salsa';

  @override
  String get cravingCatSalad => 'Ensalada';

  @override
  String get cravingCatSnack => 'Tentempié';

  @override
  String get cravingCatMainDish => 'Plato principal';

  @override
  String get cravingCatPasta => 'Pasta';

  @override
  String get cravingCatRice => 'Platos de arroz';

  @override
  String get cravingCatCasserole => 'Cazuela';

  @override
  String get cravingCatUnder20 => 'Menos de 20 min';

  @override
  String get cravingCatUnder30 => 'Menos de 30 min';

  @override
  String get cravingCat5Ings => '5 ingredientes o menos';

  @override
  String get cravingCatImpressive => 'Impresionante';

  @override
  String get cravingCatCrowdPleaser => 'Para todos los gustos';

  @override
  String get cravingCatFavorites => 'Favoritos';

  @override
  String get cravingSourceMyRecipesTitle => 'Mis recetas guardadas';

  @override
  String get cravingSourceMyRecipesSubtitle => 'De tu biblioteca personal';

  @override
  String get cravingSourceCommunityTitle => 'Descubre algo nuevo';

  @override
  String get cravingSourceCommunitySubtitle => 'De la comunidad';

  @override
  String get cravingSourceBothTitle => 'Ambos: sorpréndeme';

  @override
  String get cravingSourceBothSubtitle => 'Mezcla de las tuyas y de la comunidad';

  @override
  String get cravingReshuffle => 'Mezclar de nuevo';

  @override
  String cravingFoundRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas encontradas que encajan',
      one: 'receta encontrada que encaja',
    );
    return '$count $_temp0 contigo';
  }

  @override
  String get cravingNothingFound => 'Nada encontrado para estos filtros';

  @override
  String get cravingTryBroader => 'Prueba opciones más amplias o mezcla de nuevo';

  @override
  String get cravingAdjustFilters => 'Ajustar filtros';

  @override
  String get cravingCookThis => 'Cocinar esta receta';

  @override
  String get cravingViewRecipe => 'Ver receta';

  @override
  String get cravingNext => 'Siguiente';

  @override
  String get cravingBack => 'Atrás';

  @override
  String get cravingSkipStep => 'Saltar este paso →';

  @override
  String get cravingFindRecipes => 'Buscar recetas';

  @override
  String get mergeCookbooksMenu => 'Fusionar libros de recetas';

  @override
  String get mergeCookbooksTitle => 'Fusionar libros de recetas';

  @override
  String get mergeCookbooksNameLabel => 'Nombre del nuevo libro';

  @override
  String get mergeCookbooksDefaultName => 'Libro fusionado';

  @override
  String get mergeCookbooksNeedTwo => 'Necesitas al menos 2 libros para fusionar';

  @override
  String get mergeCookbooksNoRecipes => 'No hay recetas para fusionar';

  @override
  String mergeCookbooksMerging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Fusionando $count $_temp0...';
  }

  @override
  String mergeCookbooksCreated(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '\"$name\" creado con $count $_temp0';
  }

  @override
  String mergeCookbooksFailed(String error) {
    return 'Error al fusionar: $error';
  }

  @override
  String mergeCookbooksButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'libros',
      one: 'libro',
    );
    return 'Fusionar $count $_temp0';
  }

  @override
  String get mergeCookbooksCancel => 'Cancelar';

  @override
  String get combinedIngredients => 'Ingredientes combinados';

  @override
  String get communitySubRecipe => 'Sub-receta';

  @override
  String get copyToCookbook => 'Copiar a libro';

  @override
  String get moveToCookbook => 'Mover a libro';

  @override
  String get hintCookbookSwitcher => '¡Toca el nombre del libro arriba para cambiar entre tus libros de recetas!';

  @override
  String get paywallPlanPremium => 'Premium';

  @override
  String get paywallPricePremium => '\$6.99';

  @override
  String get paywallSublinePremium => 'pago único, tuyo para siempre';

  @override
  String get paywallFeatureCloudSync => 'Sincronización en la nube en todos los dispositivos';

  @override
  String get paywallFeatureStepPhotos => 'Fotos paso a paso';

  @override
  String get paywallFeatureAutoBackups => 'Copias de seguridad automáticas';

  @override
  String get paywallPlanFamily => 'Familiar';

  @override
  String get paywallSublineFamily => 'pago único, comparte con 30 personas';

  @override
  String get paywallFeatureEverythingPremium => 'Todo lo de Premium';

  @override
  String get paywallFeatureFamilySync => 'Hasta 30 miembros de la familia sincronizados';

  @override
  String get paywallFeatureSharedCookbooks => 'Libros de recetas y listas de compras compartidos';

  @override
  String get paywallPriceAnchor => 'La mayoría de apps de recetas cobran \$5-10/mes. Esta no.';

  @override
  String get paywallTrustLine => 'Paga una vez, tuyo para siempre.';

  @override
  String get paywallPrivacyPolicy => 'Política de privacidad';

  @override
  String get paywallTerms => 'Términos';

  @override
  String get paywallPurchaseSuccess => '¡Compra exitosa!';

  @override
  String get paywallCheckoutOpened => 'Completa tu compra en la ventana del navegador que se acaba de abrir.';

  @override
  String get paywallWebComingSoonDesc => 'Las compras dentro de la app para web estarán disponibles pronto. Usa la app móvil para suscribirte.';

  @override
  String get paywallCompareFree => 'Gratis';

  @override
  String get paywallCompareUnlimitedRecipes => 'Recetas ilimitadas';

  @override
  String get paywallCompareCloudSync => 'Sincronización en la nube';

  @override
  String get paywallCompareFamilySharing => 'Compartir en familia';

  @override
  String linkCurrentlyLinked(int count) {
    return '$count actualmente vinculadas';
  }

  @override
  String get linkSearchRecipes => 'Buscar recetas...';

  @override
  String linkAvailable(int count) {
    return '$count disponibles';
  }

  @override
  String linkNoMatch(String query) {
    return 'Sin resultados para \"$query\"';
  }

  @override
  String get linkNoRecipesAvailable => 'No hay recetas disponibles';

  @override
  String linkFoundInOtherCookbooks(int count) {
    return '$count encontradas en otros libros';
  }

  @override
  String get linkCopyToCookbookNote => 'Las recetas de otros libros se copiarán a este libro al vincularlas.';

  @override
  String get linkWillBeCopied => 'Se copiará a este libro';

  @override
  String get bulkCopyLabel => 'Copiar';

  @override
  String get bulkDeleteLabel => 'Eliminar';

  @override
  String get bulkMoveLabel => 'Mover';

  @override
  String get bulkPinned => 'Fijada';

  @override
  String get recipeListCreateCookbookFirst => 'Crea otro libro primero';

  @override
  String recipeListRecipesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas copiadas',
      one: 'receta copiada',
    );
    return '$count $_temp0';
  }

  @override
  String recipeListRecipesMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas movidas',
      one: 'receta movida',
    );
    return '$count $_temp0';
  }

  @override
  String selectAllBar(int selectedCount, int totalCount) {
    return '$selectedCount de $totalCount seleccionadas';
  }

  @override
  String get sortAToZ => 'A a Z';

  @override
  String get sortZToA => 'Z a A';

  @override
  String get sortNewest => 'Más recientes';

  @override
  String get sortOldest => 'Más antiguas';

  @override
  String get sortRating => 'Valoración';

  @override
  String get sortQuickest => 'Más rápidas';

  @override
  String get sortFavorites => 'Favoritos';

  @override
  String get viewSizeSmall => 'Pequeño';

  @override
  String get viewSizeMedium => 'Mediano';

  @override
  String get viewSizeLarge => 'Grande';

  @override
  String trashSelectedCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String trashBulkRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas restauradas',
      one: 'receta restaurada',
    );
    return '$count $_temp0';
  }

  @override
  String trashBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '¿Eliminar permanentemente $count $_temp0? Esto no se puede deshacer.';
  }

  @override
  String trashDeletingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return 'Eliminando $count $_temp0...';
  }

  @override
  String trashBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas eliminadas',
      one: 'receta eliminada',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerExpired => 'Este enlace de compartir ha expirado';

  @override
  String get shareViewerExpiredLabel => 'Expirado';

  @override
  String get shareViewerFailed => 'Error al cargar las recetas compartidas';

  @override
  String get shareViewerNoConnection => 'Sin conexión a internet';

  @override
  String shareViewerHoursRemaining(int hours) {
    return 'Quedan ${hours}h';
  }

  @override
  String shareViewerMinutesRemaining(int minutes) {
    return 'Quedan ${minutes}m';
  }

  @override
  String shareViewerRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recetas',
      one: 'receta',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerUntitled => 'Receta sin título';

  @override
  String get subRecipeSheetCopyTitle => '¿Copiar con las sub-recetas?';

  @override
  String get subRecipeSheetMoveTitle => '¿Mover con las sub-recetas?';

  @override
  String get subRecipeSheetDeleteTitle => '¿Eliminar la receta y las sub-recetas?';

  @override
  String get subRecipeSheetPublishTitle => '¿Publicar con las sub-recetas?';

  @override
  String get subRecipeSheetDownloadTitle => '¿Descargar con las sub-recetas?';

  @override
  String subRecipeSheetSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta receta enlaza $count sub-recetas',
      one: 'Esta receta enlaza 1 sub-receta',
    );
    return '$_temp0. Desmarca las que no quieras incluir.';
  }

  @override
  String subRecipeUsedInOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas más',
      one: '1 receta más',
    );
    return 'Se usa en $_temp0';
  }

  @override
  String get subRecipeUsedNowhere => 'No se usa en ninguna otra receta';

  @override
  String autoLinkedSubRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'se enlazaron automáticamente $count sub-recetas',
      one: 'se enlazó automáticamente 1 sub-receta',
    );
    return '$_temp0';
  }

  @override
  String get importNearDuplicateExisting => 'Existe una similar';

  @override
  String get importNearDuplicateInternal => 'Similar en el lote';

  @override
  String get backupReminderTitle => 'La sincronización en la nube está desactivada';

  @override
  String backupReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La última copia fue hace $count días',
      one: 'La última copia fue hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get backupReminderNever => 'Inicia sesión para mantener tus recetas sincronizadas, o haz una copia manualmente.';

  @override
  String get backupReminderAction => 'Iniciar sesión';

  @override
  String get backupReminderSnooze => 'Recordármelo más tarde';

  @override
  String get communityDownloadIncludeSubRecipesTitle => '¿Incluir las sub-recetas enlazadas?';

  @override
  String communityDownloadIncludeSubRecipesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las recetas que seleccionaste hacen referencia a $count sub-recetas. ¿Incluirlas para que los enlaces no se rompan?',
      one: 'Las recetas que seleccionaste hacen referencia a 1 sub-receta. ¿Incluirla para que el enlace no se rompa?',
    );
    return '$_temp0';
  }

  @override
  String get communityDownloadIncludeSubRecipes => 'Incluir sub-recetas';

  @override
  String get communityDownloadSkipSubRecipes => 'Omitirlas';

  @override
  String get actionMove => 'Mover';

  @override
  String get communityDownload => 'Descargar';

  @override
  String get exportFullZip => 'Copia de seguridad completa (ZIP)';

  @override
  String get exportFullZipSubtitle => 'Todos los datos + imágenes en un archivo portátil';

  @override
  String get importFromFileSubtitle => 'Admite archivos .json y .zip de respaldo';

  @override
  String get importErrorNoPicker => 'No se pudo abrir el selector de archivos. Inténtalo de nuevo.';

  @override
  String get importErrorUnreadable => 'No se pudo leer este archivo de copia de seguridad. Puede estar dañado o incompleto.';

  @override
  String get importErrorNotABackup => 'Este archivo no es una copia de seguridad de Recipe Spellbook.';

  @override
  String get importErrorMissingData => 'Este archivo zip no es una copia de seguridad de Recipe Spellbook. No contiene ningún data.json.';

  @override
  String get importErrorRestoreFailed => 'No se pudo restaurar esta copia de seguridad. No se importó nada.';

  @override
  String get exportAdvanced => 'Opciones avanzadas';

  @override
  String get exportCurrentCookbookSubtitle => 'Archivo JSON solo del libro actual';

  @override
  String get exportJsonCustom => 'Exportación JSON personalizada';

  @override
  String get editAsText => 'Editar como texto';

  @override
  String get editAsList => 'Editar como lista';

  @override
  String get stepsBulkEditHint => 'Separa cada paso con una línea en blanco';

  @override
  String get stepsBulkEditImagesWarning => 'Algunas fotos de los pasos pueden perderse si cambias el número de pasos.';

  @override
  String get publishToCommunity => 'Publicar en la comunidad';

  @override
  String get publishSingleRecipeTitle => 'Publicar receta';

  @override
  String get publishSingleRecipeBody => 'Comparte esta receta en el feed de la comunidad. Las actualizaciones no se sincronizan, así que vuelve a publicar para enviar los cambios.';

  @override
  String get publishSingleRecipeAction => 'Publicar';

  @override
  String get publishSingleRecipeSuccess => '¡Publicada!';

  @override
  String get creatorsYouFollow => 'Creadores que sigues';

  @override
  String get noCreatorsYouFollow => 'Sigue a creadores para ver aquí sus últimas publicaciones.';

  @override
  String get shoppingAlsoAddToMealPlan => 'Añadir también al plan de comidas';

  @override
  String shoppingMealPlanAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se añadieron $count recetas al plan de comidas',
      one: 'Se añadió 1 receta al plan de comidas',
    );
    return '$_temp0';
  }

  @override
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount recetas',
      one: '1 receta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredientCount,
      locale: localeName,
      other: '$ingredientCount ingredientes seleccionados',
      one: '1 ingrediente seleccionado',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String shoppingItemsFromRecipes(int itemCount, int recipeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount artículos',
      one: '1 artículo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount recetas',
      one: '1 receta',
    );
    return '$_temp0 de $_temp1';
  }

  @override
  String shoppingAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Agregar $count artículos a la lista',
      one: 'Agregar 1 artículo a la lista',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAddingToList => 'Agregando…';

  @override
  String get shoppingMarkBought => 'Marcar como comprado';

  @override
  String get shoppingDeleteChecked => 'Eliminar marcados';

  @override
  String get shareLinkEditDesc => 'Cualquiera con el enlace puede unirse y editar esta lista';

  @override
  String get shareLinkCheckDesc => 'Cualquiera con el enlace puede unirse y marcar artículos';

  @override
  String get shareLinkViewDesc => 'Cualquiera con el enlace puede ver esta lista';

  @override
  String get communityICookedThis => 'La cociné';

  @override
  String get communityICookedThisActive => 'Cocinada';

  @override
  String get communitySignInToMarkCooked => 'Inicia sesión para marcar las recetas que has cocinado y sumarte a su contador.';

  @override
  String get communityRepublishRecipes => 'Actualizar la versión publicada';

  @override
  String get communityRepublishRecipesBody => 'Reemplaza el contenido de la receta publicada con tu versión actual. Se conservan las valoraciones y las descargas.';

  @override
  String get communityRepublishRecipesAction => 'Actualizar';

  @override
  String get communityRepublishSuccess => 'Versión publicada actualizada';

  @override
  String get shoppingItemRemoved => 'Artículo eliminado';

  @override
  String shoppingItemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos eliminados',
      one: '1 artículo eliminado',
    );
    return '$_temp0';
  }

  @override
  String get publicationUnpublished => 'Sin publicar';

  @override
  String get cookModeVoiceTitle => 'Control por voz';

  @override
  String get cookModeVoiceListening => 'Escuchando… di \"next\", \"back\", \"pause\" o \"set timer\"';

  @override
  String get cookModeVoiceUnavailable => 'El control por voz no está disponible en este dispositivo';

  @override
  String get communityRepublishSourceMissing => 'No se encontró la receta original en este dispositivo. Publícala de nuevo desde la receta para compartir una versión actualizada.';

  @override
  String get importNothingSaved => 'La importación falló: no se guardó nada. Inténtalo de nuevo.';

  @override
  String get unsavedChangesBody => 'Tienes cambios sin guardar. ¿Salir sin guardar?';

  @override
  String get unsavedKeepEditing => 'Seguir editando';

  @override
  String get unsavedDiscard => 'Descartar';

  @override
  String get ingredientMakeHeader => 'Convertir en encabezado de sección';

  @override
  String get ingredientMakeIngredient => 'Convertir en ingrediente';

  @override
  String get shoppingMoveToList => 'Mover a la lista';

  @override
  String get shoppingNoOtherLists => 'No hay otras listas a las que mover';

  @override
  String shoppingMovedToList(String name) {
    return 'Movido a $name';
  }

  @override
  String get exportSaveToDevice => 'Guardar en el dispositivo';

  @override
  String get exportSaveToDeviceSubtitle => 'Guarda el zip de copia de seguridad en tus archivos o en Descargas';

  @override
  String get exportShareZip => 'Compartir copia de seguridad';

  @override
  String get exportShareZipSubtitle => 'Envía la copia de seguridad a otra app o dispositivo';

  @override
  String get exportSaved => 'Copia de seguridad guardada';

  @override
  String get exportZipIncludeShopping => 'Incluir listas de la compra';

  @override
  String get exportZipIncludeShoppingSubtitle => 'Añade tus listas de la compra a la copia de seguridad completa';

  @override
  String get communityPublishCookbookOption => 'Publicar un recetario';

  @override
  String get communityPublishCookbookOptionSub => 'Comparte un recetario completo (más de 5 recetas)';

  @override
  String get communityPublishSingleRecipeOption => 'Publicar una sola receta';

  @override
  String get communityPublishSingleRecipeOptionSub => 'Comparte una receta, sin necesidad de un recetario';

  @override
  String get communityPickRecipeToPublish => 'Elige una receta para publicar';

  @override
  String get communitySearchYourRecipes => 'Busca tus recetas…';

  @override
  String get chartCompactDonut => 'Compacto';

  @override
  String get nutritionPaletteTitle => 'Paleta de colores';

  @override
  String get paletteClassic => 'Clásica';

  @override
  String get paletteWarm => 'Cálida';

  @override
  String get paletteCool => 'Fría';

  @override
  String get paletteMono => 'Monocromática';

  @override
  String get plannerMonth => 'Mes';

  @override
  String get plannerWeek => 'Semana';

  @override
  String get plannerDay => 'Día';

  @override
  String get addItem => 'Añadir artículo';

  @override
  String get quickAddHint => 'Añadir un artículo…';

  @override
  String get recentlyAdded => 'Recién añadido';

  @override
  String get recipeEditIngredientsSteps => 'Ingredientes e instrucciones';

  @override
  String get plannerPrevMonth => 'Mes anterior';

  @override
  String get plannerNextMonth => 'Mes siguiente';

  @override
  String get plannerPrevDay => 'Día anterior';

  @override
  String get plannerNextDay => 'Día siguiente';

  @override
  String get joinLinkMenuLabel => 'Unirse con un enlace de invitación';

  @override
  String get joinLinkMenuSubtitle => 'Lista compartida, recetario o familia';

  @override
  String get joinLinkTitle => 'Unirse con un enlace de invitación';

  @override
  String get joinLinkTitleList => 'Unirse a una lista compartida';

  @override
  String get joinLinkTitleCookbook => 'Unirse a un recetario compartido';

  @override
  String get joinLinkTitleFamily => 'Unirse a una familia';

  @override
  String get joinLinkListSubtitle => 'Pega un enlace de invitación que te enviaron';

  @override
  String get joinLinkBody => 'Pega el enlace o el código de invitación que te enviaron. Sirve para listas de compras compartidas, recetarios e invitaciones familiares.';

  @override
  String get joinLinkHint => 'Pega un enlace o código de invitación';

  @override
  String get joinLinkFromClipboard => 'Completado desde tu portapapeles';

  @override
  String get joinLinkInvalid => 'Eso no parece un enlace ni un código de invitación';

  @override
  String get joinLinkOffline => 'No se pudo comprobar ese código. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get inviteTryAnother => 'Probar otro enlace';

  @override
  String get inviteErrorNetwork => 'Sin conexión. Revisa tu internet e inténtalo de nuevo.';

  @override
  String get inviteErrorSessionExpired => 'Tu sesión expiró. Vuelve a iniciar sesión para continuar.';

  @override
  String get shareViewerTitleList => 'Lista de compras compartida';

  @override
  String get shareViewerTitleCookbook => 'Recetario compartido';

  @override
  String get shareViewerTitleLink => 'Enlace compartido';

  @override
  String get shareViewerLoadFailed => 'No se pudo cargar este enlace';

  @override
  String get shareViewerExpiredHint => 'Pide un enlace nuevo a quien lo compartió, o pega otro.';

  @override
  String get shareViewerJoinList => 'Unirse a esta lista';

  @override
  String get shareViewerAddToLists => 'Agregar a mis listas';

  @override
  String shareViewerJoinCookbook(String name) {
    return 'Unirse a \"$name\"';
  }

  @override
  String get shareViewerSignInToJoinList => 'Inicia sesión para unirte a esta lista de compras. Te agregaremos en cuanto inicies sesión.';

  @override
  String get shareViewerSignInToJoinCookbook => 'Inicia sesión para colaborar en este recetario. Te agregaremos en cuanto inicies sesión.';

  @override
  String get shareViewerJoinedList => '¡Te uniste! Está en tu pestaña Compras.';

  @override
  String get shareViewerJoinedCookbook => '¡Te uniste! Está en tus recetarios.';

  @override
  String get shareViewerOwnItem => 'Esto es tuyo. Ya lo tienes.';

  @override
  String get shareViewerJoinNeedsSubscription => 'Colaborar en recetarios requiere una suscripción.';

  @override
  String get shareViewerOwnerLapsed => 'La suscripción del propietario ya no está activa, así que este recetario no se puede compartir ahora.';

  @override
  String get shareViewerNotCollab => 'Este enlace es una copia única, no una invitación para colaborar.';

  @override
  String get shareViewerJoinFailed => 'No pudimos unirte. Inténtalo de nuevo.';

  @override
  String get familyJoinWithCodeOrLink => 'Unirse con código o enlace';

  @override
  String get familySignInToUse => 'Inicia sesión para crear una familia o unirte a una.';

  @override
  String get familyInviteMember => 'Invitar a un familiar';

  @override
  String familyInviteSheetTitle(String familyName) {
    return 'Invitar a la familia $familyName';
  }

  @override
  String get familyInviteSheetBody => 'Pídele que escanee este código con la cámara de su teléfono, o envíale el enlace. También puede pegar el enlace o el código en Familia → Unirse con código o enlace.';

  @override
  String get familyInviteCode => 'Código de invitación';

  @override
  String get familyInviteLink => 'Enlace de invitación';

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count lugares',
      one: 'Queda 1 lugar',
    );
    return '$_temp0';
  }

  @override
  String get familyFullTitle => 'Tu familia está completa';

  @override
  String familyFullOwnerBody(int max) {
    return 'Los $max lugares están ocupados. Quita a un miembro o mejora tu plan para invitar a alguien nuevo.';
  }

  @override
  String familyFullMemberBody(int max) {
    return 'Los $max lugares están ocupados. Pide al propietario de la familia que haga lugar.';
  }

  @override
  String get familyAloneHint => 'Nadie más se ha unido todavía. Invita a alguien para empezar a compartir.';

  @override
  String get familyYou => 'Tú';

  @override
  String get familyPantrySwitch => 'Compartir mi despensa con la familia';

  @override
  String get familyPantryHint => 'Todos los que activen esto usan una sola despensa: lo que uno añade o gasta, los demás lo ven.';

  @override
  String familyPantrySharedBy(String names) {
    return 'Comparten la despensa: $names';
  }

  @override
  String get familyPantryNobody => 'Nadie comparte su despensa todavía.';

  @override
  String get familyPantryOn => 'Tu despensa ahora es la despensa familiar.';

  @override
  String get familyPantryOff => 'Tu despensa vuelve a ser tuya, con una copia de lo que había en la despensa familiar.';

  @override
  String get familyPantryFailed => 'No se pudo cambiar el uso compartido de la despensa. Inténtalo de nuevo.';

  @override
  String get pantryFamilyShared => 'Esta es la despensa de tu familia: los cambios aquí los ve todo el que la comparte.';

  @override
  String get familyErrorSubscription => 'Se necesita un plan Premium para crear una familia.';

  @override
  String get familyErrorFull => 'Esta familia está completa.';

  @override
  String get familyErrorAlreadyInFamily => 'Ya estás en una familia. Sal de ella primero para unirte a otra.';

  @override
  String get familyErrorInvalidCode => 'Ese código de invitación no es válido. Revísalo o pide un enlace nuevo.';

  @override
  String get familyJoinScreenTitle => 'Invitación familiar';

  @override
  String familyJoinPrompt(String familyName) {
    return '¿Unirte a $familyName?';
  }

  @override
  String familyJoinInvitedBy(String name) {
    return '$name te invitó a compartir recetarios, listas de compras y planes de comidas.';
  }

  @override
  String familyJoinGenericPrompt(String code) {
    return '¿Unirte a la familia con el código de invitación $code?';
  }

  @override
  String get familyJoinSignIn => 'Inicia sesión para unirte a esta familia. Te unirás en cuanto inicies sesión.';

  @override
  String get familyJoinConfirm => 'Unirse a la familia';

  @override
  String familyJoinAlreadyMember(String familyName) {
    return 'Ya estás en $familyName.';
  }

  @override
  String familyJoinInOtherFamily(String familyName) {
    return 'Ya estás en $familyName. Sal de esa familia primero para unirte a esta.';
  }

  @override
  String familyJoinFullBody(String familyName, int max) {
    return '$familyName está completa ($max de $max miembros). Pide al propietario que quite a alguien o que mejore su plan.';
  }

  @override
  String get familyJoinOpenFamily => 'Abrir familia';

  @override
  String get familyJoinInvalid => 'Esta invitación familiar ya no es válida';

  @override
  String get familyJoinInvalidHint => 'Puede que el código de invitación haya cambiado. Pide un enlace nuevo o pega otro.';

  @override
  String get importLinksNotSaved => 'no se pudieron guardar los enlaces entre recetas';

  @override
  String importStoppedSomeFailed(int imported, int total, int failed) {
    return '$imported de $total recetas importadas, $failed con error';
  }

  @override
  String get importDuplicateCheckFailed => 'no se pudieron buscar duplicados';

  @override
  String scanProductFrom(String brand) {
    return 'Producto escaneado de $brand';
  }

  @override
  String get scanProductNoName => 'Este producto no tiene nombre para añadirlo a la lista de la compra.';

  @override
  String communityUsedInRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usada en $count recetas',
      one: 'Usada en 1 receta',
    );
    return '$_temp0';
  }

  @override
  String communityPhotosNotDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron descargar $count fotos',
      one: 'No se pudo descargar 1 foto',
    );
    return '$_temp0';
  }

  @override
  String communityRecipesSelected(int selected, int total) {
    return '$selected de $total seleccionadas';
  }

  @override
  String get communityPublishUnderReview => 'Tu publicación está en revisión. Será visible cuando se apruebe.';

  @override
  String communityTagsSelected(int count, int max) {
    return '$count/$max etiquetas seleccionadas';
  }

  @override
  String communityPublishPhotosRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La moderación no aceptó $count fotos y se omitieron en:',
      one: 'La moderación no aceptó 1 foto y se omitió en:',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishPhotosFailedTitle => 'Algunas fotos no se subieron';

  @override
  String get communityPublishPhotosFailedBody => 'No se publicó nada. Estas recetas tienen fotos que no se pudieron subir:';

  @override
  String get communityRetryFailedPhotos => 'Reintentar fotos fallidas';

  @override
  String communityPublishRateLimitWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Límite de subida alcanzado. Continuando en $seconds segundos',
      one: 'Límite de subida alcanzado. Continuando en 1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishServerBusy => 'Todavía se está procesando otra subida. Inténtalo de nuevo en unos minutos.';

  @override
  String get communityPublishDailyLimit => 'Esto superaría el límite diario de subida de fotos. Inténtalo mañana o publica sin fotos.';

  @override
  String get communityFeedLoadMoreFailed => 'No se pudieron cargar más';

  @override
  String get notifDownloadsOffer => 'Avisarme de las descargas';

  @override
  String get notifDownloadsOn => 'Recibirás una notificación cuando alguien lo descargue.';

  @override
  String get notifPermissionDenied => 'Las notificaciones de Recipe Spellbook están desactivadas. Actívalas en los ajustes del dispositivo.';

  @override
  String get notifPushUnavailable => 'No se pudo registrar este dispositivo para recibir notificaciones. Inténtalo más tarde.';

  @override
  String get signInFailed => 'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get signInTransferExpired => 'El inicio de sesión de tu otro dispositivo ha caducado. Vuelve a iniciar sesión en este dispositivo.';

  @override
  String get paywallPurchasePending => 'Tu compra se está procesando. Premium se desbloqueará en cuanto la tienda la confirme.';

  @override
  String get syncNotInPlan => 'Tu plan no incluye la sincronización en la nube';

  @override
  String transferRowsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron guardar $count elementos en este dispositivo.',
      one: 'No se pudo guardar 1 elemento en este dispositivo.',
    );
    return '$_temp0 Para volver a intentarlo, introduce el mismo código de nuevo antes de que pase un día.';
  }

  @override
  String backupPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copia de seguridad guardada, pero faltan $count fotos.',
      one: 'Copia de seguridad guardada, pero falta 1 foto.',
    );
    return '$_temp0 Las fotos que solo están en la nube necesitan conexión a internet. Conéctate y vuelve a hacer la copia para incluirlas.';
  }

  @override
  String get deleteAllDataAccountFailed => 'No se pudo eliminar tu cuenta, así que no se ha eliminado nada. Comprueba tu conexión a internet e inténtalo de nuevo.';

  @override
  String get addRecipeSheetTitle => 'Agregar una receta';

  @override
  String get addRecipeSheetSubtitle => 'Pega un enlace de Instagram, TikTok, un sitio web o de donde sea.';

  @override
  String addRecipeSheetPlatformLink(String platform) {
    return 'Enlace de $platform';
  }

  @override
  String get addRecipeSheetLinkHint => 'Pega el enlace de una receta…';

  @override
  String get addRecipeSheetPasteFromClipboard => 'Pegar enlace del portapapeles';

  @override
  String get addRecipeSheetImportFromLink => 'Importar receta desde enlace';

  @override
  String addRecipeSheetImportFrom(String platform) {
    return 'Importar desde $platform';
  }

  @override
  String get addRecipeSheetImportRecipe => 'Importar receta';

  @override
  String get addRecipeSheetOtherWay => 'o de otra forma';

  @override
  String get addRecipeSheetPhoto => 'Foto';

  @override
  String get addRecipeSheetPasteText => 'Pegar texto';

  @override
  String get addRecipeSheetAi => 'IA';

  @override
  String get addRecipeSheetScan => 'Escanear';

  @override
  String get addRecipeSheetHowToImport => 'Cómo importar';

  @override
  String get addRecipeSheetTypeItIn => 'Escríbela a mano';

  @override
  String addRecipeSheetGrabbing(String platform) {
    return 'Obteniendo la receta de $platform…';
  }

  @override
  String get addRecipeNothingToPaste => 'No hay nada que pegar. Copia primero el enlace de una receta.';

  @override
  String get addRecipePasteLinkFirst => 'Pega primero el enlace de una receta.';

  @override
  String get addRecipeNotALink => 'Eso no parece el enlace de una receta. Pega un enlace que empiece por https://, o usa “Pegar texto” más abajo.';

  @override
  String get addRecipeNoRecipeInJson => 'No pudimos leer una receta en ese JSON. Para recetas generadas con IA, usa la opción “IA” de abajo.';

  @override
  String get addRecipeInvalidJson => 'Parecen datos de una receta, pero no es un JSON válido. Cópialo completo e inténtalo de nuevo.';

  @override
  String get addRecipeNoRecipeInText => 'No encontramos ninguna receta en ese texto. Para recetas largas, usa “Pegar texto” más abajo.';

  @override
  String get addRecipeLinkUnreachable => 'No se pudo acceder a ese enlace. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get addRecipeLinkNeedsLogin => 'Esa página requiere iniciar sesión, así que no podemos leerla. Prueba con un enlace público.';

  @override
  String get addRecipeLinkNotFound => 'No se encontró ese enlace. Revisa bien la URL.';

  @override
  String get addRecipeLinkUnreadable => 'No pudimos leer una receta en ese enlace. Prueba con otro enlace o pega el texto de la receta abajo.';

  @override
  String addRecipeAddedToShopping(String item) {
    return 'Agregado a la lista de compras: $item';
  }

  @override
  String addRecipeAddToShoppingFailed(String error) {
    return 'No se pudo agregar a la lista de compras: $error';
  }

  @override
  String get paywallHeadline => 'Sincroniza recetas, recetarios y más\ncon tu familia';

  @override
  String get recipeEnhanceWithAi => 'Mejorar con IA';

  @override
  String featureGateRequiresTier(String tier) {
    return 'Requiere $tier o superior';
  }

  @override
  String featureGateUpgradeBody(String tier, String feature) {
    return 'Esta función requiere $tier o superior. Mejora tu plan para acceder a $feature y más.';
  }

  @override
  String get gatedFeatureCreatorPage => 'Página de creador';

  @override
  String get gatedFeatureCustomDomain => 'Dominio personalizado';

  @override
  String get storageLimitReachedTitle => 'Límite de almacenamiento alcanzado';

  @override
  String storageLimitReachedBody(String used, String limit) {
    return 'Has usado $used MB de tu límite de $limit. Elimina algunas fotos o mejora tu plan para tener más espacio.';
  }

  @override
  String get familySheetPermCanEdit => 'Puede editar';

  @override
  String get familySheetPermCanEditDesc => 'Agregar y editar recetas';

  @override
  String get familySheetPermViewOnly => 'Solo ver';

  @override
  String get familySheetPermViewOnlyDesc => 'No puede hacer cambios';

  @override
  String get familySheetPermEditItems => 'Editar artículos';

  @override
  String get familySheetPermEditItemsDesc => 'Agregar, quitar y marcar';

  @override
  String get familySheetPermCheckItems => 'Marcar artículos';

  @override
  String get familySheetPermCheckItemsDesc => 'Solo marcar artículos';

  @override
  String get familySheetCollaborateLive => 'Colaborar en vivo';

  @override
  String get familySheetInviteViewCookbook => 'Invita a personas a ver este recetario';

  @override
  String get familySheetInviteEditCookbook => 'Invita a personas a ver o editar este recetario';

  @override
  String get familySheetCookbookNeedsPlan => 'Colaborar en vivo en recetarios requiere una suscripción. Compartir listas de compras es gratis.';

  @override
  String get familySheetPeopleWithAccess => 'Personas con acceso';

  @override
  String get familySheetInviteWithLink => 'Invitar con un enlace';

  @override
  String get familySheetCreateInviteLink => 'Crear enlace de invitación';

  @override
  String get familySheetSendCopy => 'Enviar una copia';

  @override
  String get familySheetSendCopySubtitle => 'Una copia única que pueden importar (expira en 24 h)';

  @override
  String get familySheetInviteCopied => 'Enlace de invitación copiado. Envíalo a quien quieras.';

  @override
  String get familySheetAnyoneCanJoin => 'Cualquiera con este enlace puede unirse';

  @override
  String get enhanceCopied => '¡Copiado! Pégalo en ChatGPT, Claude o cualquier IA.';

  @override
  String get enhanceRecipeUpdated => 'Receta actualizada.';

  @override
  String enhanceUpdateFailed(String error) {
    return 'No se pudo actualizar la receta: $error';
  }

  @override
  String get enhanceBackToEdit => 'Volver a editar';

  @override
  String get enhanceLoadFailed => 'No se pudo cargar esta receta.';

  @override
  String get enhanceIntroTitle => 'Ordena esta receta con cualquier IA';

  @override
  String get enhanceIntroBody => 'Agrega encabezados de sección, escribe las cantidades exactas en cada paso y ordena el formato, sin cambiar tus ingredientes ni tu método. Tus fotos, tu valoración y tus notas se conservan.';

  @override
  String get enhanceStep1Title => 'Copia tu receta + las instrucciones';

  @override
  String get enhanceCopyButton => 'Copiar receta + prompt';

  @override
  String get enhanceStep2Title => 'Pégalo en ChatGPT, Claude o cualquier IA';

  @override
  String get enhanceStep2Body => 'La IA devuelve el JSON actualizado de la receta. Copia ese JSON.';

  @override
  String get enhanceStep3Title => 'Pega aquí el JSON de la IA';

  @override
  String get enhancePreviewChanges => 'Ver los cambios';

  @override
  String get enhanceAccept => 'Aceptar y actualizar la receta';

  @override
  String enhanceSectionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count secciones',
      one: '+1 sección',
    );
    return '$_temp0';
  }

  @override
  String enhanceIngredientCount(int before, int after) {
    return 'Ingredientes $before → $after';
  }

  @override
  String enhanceStepCount(int before, int after) {
    return 'Pasos $before → $after';
  }

  @override
  String get enhanceCourseAdded => 'Plato agregado';

  @override
  String get enhanceCategoryAdded => 'Categoría agregada';

  @override
  String get enhanceFormattingRefined => 'Formato mejorado';

  @override
  String get enhanceWhatChanged => 'Qué cambió';

  @override
  String get enhanceIngredientCountWarning => 'Atención: cambió el número de ingredientes. Comprueba que no falte nada antes de aceptar.';

  @override
  String get enhanceResult => 'Resultado';

  @override
  String get enhanceCompare => 'Comparar';

  @override
  String get enhanceAdded => 'Agregado';

  @override
  String get enhanceRemoved => 'Eliminado';

  @override
  String aiRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas encontradas',
      one: '1 receta encontrada',
    );
    return '$_temp0';
  }

  @override
  String get aiCopyPromptHelp => 'Copia este prompt, pégalo en cualquier IA (ChatGPT, Claude, Gemini) junto con tu receta y luego pega la respuesta abajo.';

  @override
  String get aiWeirdFormatTip => '¿Tienes recetas en un formato raro? Pégalas en cualquier IA gratuita (ChatGPT, Claude, etc.) con este prompt y las convertirá por ti. ¡Funciona con hojas de cálculo, correos, capturas de pantalla y más!';

  @override
  String get aiPasteResponseTitle => 'Pegar respuesta de la IA';

  @override
  String get aiTipsBody => 'Funciona con cualquier IA. También puedes tomar una foto de una receta y pegarla con el prompt. Si el JSON tiene errores, pide a la IA que los corrija.';

  @override
  String get nutriSheetReviewTitle => 'Revisión nutricional';

  @override
  String get nutriSheetReviewHint => 'Toca los ingredientes de abajo para cambiar el alimento USDA asociado o introducir los valores a mano.';

  @override
  String nutriSheetManuallyEdited(int count) {
    return 'Editados a mano: $count';
  }

  @override
  String nutritionCalCount(int count) {
    return '$count cal';
  }

  @override
  String get nutritionCalUnit => 'cal';

  @override
  String get nutriSheetTapIngredientHint => 'Toca cualquier ingrediente para cambiar el alimento USDA asociado o introducir la información nutricional a mano.';

  @override
  String nutriSheetResultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultados encontrados',
      one: '1 resultado encontrado',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalPerServing(int count) {
    return '$count cal por porción';
  }

  @override
  String get nutriSheetLinkedRecipe => 'Receta vinculada';

  @override
  String nutriSheetRecipesLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas vinculadas',
      one: '1 receta vinculada',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalTotal(int count) {
    return '$count cal en total';
  }

  @override
  String get nutriSheetNoData => 'Sin datos nutricionales';

  @override
  String nutriSheetFromRecipe(String recipe) {
    return 'Nutrición de $recipe';
  }

  @override
  String get nutriSheetFromLinkedRecipe => 'Nutrición de la receta vinculada';

  @override
  String get nutriSheetNoDataOpenRecipe => 'Sin datos nutricionales. Abre la receta para calcularlos primero.';

  @override
  String get nutriSheetRecipeScale => 'Escala de la receta';

  @override
  String get nutriSheetRecipeScaleHint => '¿Cuánto de la receta vinculada usa este ingrediente?';

  @override
  String get nutritionFactsTitle => 'Información nutricional';

  @override
  String get recipeEditDetailedNutrition => 'Nutrición detallada';

  @override
  String get listGenExitBody => '¿Seguro que quieres salir del generador de lista de compras? Se perderán los cambios sin guardar.';

  @override
  String get listGenChooseLinked => 'Elegir recetas vinculadas';

  @override
  String get listGenChooseLinkedBody => 'Algunos ingredientes están vinculados a varias recetas. Selecciona cuáles incluir.';

  @override
  String get listGenSelectIngredients => 'Seleccionar ingredientes';

  @override
  String get listGenReviewAdd => 'Revisar y agregar';

  @override
  String listGenInRecipe(String recipe) {
    return 'en $recipe';
  }

  @override
  String listGenLinksTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vinculado a $count recetas. Selecciona cuáles incluir:',
      one: 'Vinculado a 1 receta. Selecciona si quieres incluirla:',
    );
    return '$_temp0';
  }

  @override
  String listGenSelectedOf(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'ingredientes',
      one: 'ingrediente',
    );
    return '$selected/$total $_temp0';
  }

  @override
  String get listGenLinkedBadge => 'vinculado';

  @override
  String get listGenPantryBadge => 'despensa';

  @override
  String listGenSeeBelow(String title) {
    return 'Ver “$title” abajo';
  }

  @override
  String get shoppingSharingStopped => 'Se dejó de compartir';

  @override
  String get shoppingStopSharingOnly => 'Solo dejar de compartir';

  @override
  String get shoppingShopOnInstacart => 'Comprar en Instacart';

  @override
  String shoppingNamedItemRemoved(String name) {
    return 'Se quitó $name';
  }

  @override
  String get exportLinkedTitle => '¿Exportar recetas vinculadas?';

  @override
  String exportLinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta receta tiene $count recetas vinculadas:',
      one: 'Esta receta tiene 1 receta vinculada:',
    );
    return '$_temp0';
  }

  @override
  String get exportLinkedQuestion => '¿Quieres incluirlas en la exportación para que los vínculos se conserven al importar?';

  @override
  String exportOnlyRecipe(String title) {
    return 'Solo $title';
  }

  @override
  String get exportLinkedAll => 'Exportar todo';

  @override
  String get pdfLinkedRecipes => 'Recetas vinculadas';

  @override
  String taxonomyCourseExists(String name) {
    return 'El plato “$name” ya existe';
  }

  @override
  String taxonomyCategoryExists(String name) {
    return 'La categoría “$name” ya existe';
  }

  @override
  String taxonomyCreateError(String error) {
    return 'Error al crear: $error';
  }

  @override
  String get shareViewerLiveCollab => 'colaboración en vivo';

  @override
  String get shareViewerAddedToLists => 'Agregada a tus listas';

  @override
  String get cookbookPeopleTitle => 'Personas en este recetario';

  @override
  String cravingMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count pasos más',
      one: '+ 1 paso más',
    );
    return '$_temp0';
  }

  @override
  String authSignedInAs(String name) {
    return 'Sesión iniciada como $name';
  }

  @override
  String get authSignedOut => 'Sesión cerrada';

  @override
  String get accountStatFollowers => 'seguidores';

  @override
  String get accountStatFollowing => 'siguiendo';

  @override
  String get settingsSwitchedToImported => 'Se cambió al recetario importado';

  @override
  String get resetFailedNothingDeleted => 'El restablecimiento falló: no se eliminó ningún dato.';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected de $total';
  }

  @override
  String get platformStripSemantics => 'Funciona con Instagram, TikTok, YouTube, Pinterest y cualquier sitio web de recetas';

  @override
  String get previewRecipeTitle => 'El famoso pastel de chocolate de la abuela';

  @override
  String get previewRecipeIngredients => '2 tazas de harina, 1 taza de azúcar, 3 huevos';

  @override
  String get previewIngredientFlour => '• 2 tazas de harina de trigo';

  @override
  String get previewIngredientVanilla => '• 1 cdta de extracto de vainilla';

  @override
  String get themePreviewRecipe => 'Pollo a la mantequilla';

  @override
  String get themePreviewPrimary => 'Principal';

  @override
  String get themePreviewSecondary => 'Secundario';

  @override
  String get nutriSheetEditedStatus => 'Editado manualmente';

  @override
  String get nutriSheetZeroWater => 'Agua, sin calorías';

  @override
  String get nutriSheetZeroBones => 'Huesos para caldo, no se comen';

  @override
  String get nutriSheetZeroNotEaten => 'No se come, sin calorías';

  @override
  String get nutriSheetZeroToTaste => 'Al gusto, muy poco para contar';

  @override
  String get nutriSheetZeroPinch => 'Una pizca, muy poco para contar';

  @override
  String nutriSheetLinkedNoNutrition(String title) {
    return '$title: sin datos nutricionales';
  }

  @override
  String get productReportMismatch => '¿No coincide con la etiqueta? Ver o corregir';

  @override
  String get clipScreenTitle => 'Receta desde tu navegador';

  @override
  String get clipChooseCookbookTitle => '¿En qué recetario la guardas?';

  @override
  String get clipChooseCookbookMessage => 'Elige el recetario para la receta de tu navegador.';

  @override
  String get clipNoCookbook => 'No hay ningún recetario donde guardar la receta. Crea uno y vuelve a guardar la receta.';

  @override
  String get webClipperGuideTitle => 'Web Clipper';

  @override
  String get webClipperGuideSubtitle => 'Guarda recetas desde Chrome, Edge, Brave o Firefox con un clic';

  @override
  String get webClipperStep1Title => 'Añade la extensión';

  @override
  String get webClipperStep1Desc => 'Instala Recipe Spellbook Web Clipper en Chrome, Edge, Brave o Firefox en tu ordenador.';

  @override
  String get webClipperStep2Title => 'Abre una receta';

  @override
  String get webClipperStep2Desc => 'Ve a cualquier página de recetas en ese navegador.';

  @override
  String get webClipperStep3Title => 'Haz clic en Save';

  @override
  String get webClipperStep3Desc => 'Haz clic en el botón de Recipe Spellbook de la barra de herramientas y luego en Save. O haz clic derecho en la página y elige «Save to Recipe Spellbook».';

  @override
  String get webClipperStep4Title => 'Revisa y guarda';

  @override
  String get webClipperStep4Desc => 'Deja que el navegador abra Recipe Spellbook, elige un recetario y guarda la receta desde la vista previa.';

  @override
  String get webClipperTip => 'Funciona con la app Recipe Spellbook para Windows y Mac. La extensión solo lee una página cuando haces clic y no envía nada a ningún servidor.';

  @override
  String get webClipperGetExtension => 'Obtener la extensión';

  @override
  String get videoImportFromDescription => 'De la descripción del video';

  @override
  String get videoImportFromCaptions => 'De los subtítulos';

  @override
  String get videoImportCheckText => 'Leído del texto del video. Revisa los ingredientes y los pasos antes de guardar.';

  @override
  String get videoImportNoRecipeTitle => 'No se encontró una receta escrita';

  @override
  String get videoImportNoRecipeBody => 'La descripción del video no incluye los ingredientes. La importación con IA puede leer el texto del video y convertirlo en una receta.';

  @override
  String get videoImportUseAi => 'Usar importación con IA';

  @override
  String get videoImportNoRecipe => 'No se encontró ninguna receta en la descripción ni en los subtítulos de este video.';

  @override
  String get videoImportUnavailable => 'Este video es privado, se eliminó o no está disponible.';

  @override
  String videoImportRateLimited(String platform) {
    return '$platform está limitando las solicitudes ahora mismo. Inténtalo de nuevo en unos minutos.';
  }

  @override
  String videoImportOffline(String platform) {
    return 'No se pudo conectar con $platform. Revisa tu conexión a internet e inténtalo de nuevo.';
  }

  @override
  String videoImportTimedOut(String platform) {
    return '$platform tardó demasiado en responder. Inténtalo de nuevo.';
  }

  @override
  String videoImportBlocked(String platform) {
    return '$platform no permitió que la app leyera este video. Copia la descripción y luego usa Pegar texto.';
  }

  @override
  String get videoImportInstagramBlocked => 'Instagram no compartió el texto de esta publicación. Abre la publicación, copia el texto y luego usa Pegar texto.';

  @override
  String get videoImportUnreadable => 'No se pudo leer la página de este video. Inténtalo más tarde, o copia la descripción y usa Pegar texto.';

  @override
  String get aiVideoTextIncluded => 'El texto del video se copia junto con el prompt. Pega ambos en tu chat de IA y luego pega su respuesta abajo.';

  @override
  String get plannedServingsHeading => 'Para cuántas personas';

  @override
  String plannedServingsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get plannedServingsRecipeDefault => 'Raciones de la receta';

  @override
  String plannedServingsAsWritten(String servings) {
    return 'Según la receta: $servings';
  }

  @override
  String plannedServingsBadge(int count) {
    return 'Para $count';
  }

  @override
  String get plannedServingsSaveUsual => 'Guardar como habitual';

  @override
  String get plannedServingsUsual => 'Lo habitual';

  @override
  String get plannedServingsFewer => 'Menos personas';

  @override
  String get plannedServingsMore => 'Más personas';

  @override
  String get settingsHouseholdServings => 'Tamaño del hogar';

  @override
  String get settingsHouseholdServingsUnset => 'Las raciones de cada receta';

  @override
  String get settingsHouseholdServingsHint => 'Las comidas nuevas del planificador empiezan con este número de personas y sus listas de la compra se ajustan en proporción.';

  @override
  String get cookbookUpdateAvailable => 'Actualización disponible';

  @override
  String get cookbookUpdateBannerBody => 'El creador cambió este recetario desde que lo descargaste.';

  @override
  String get cookbookUpdateReview => 'Revisar';

  @override
  String cookbookUpdateSheetTitle(String name) {
    return 'Actualizar «$name»';
  }

  @override
  String get cookbookUpdateChecking => 'Comprobando qué cambió…';

  @override
  String get cookbookUpdateLoadFailed => 'No se pudo cargar la actualización. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get cookbookUpdateUpToDate => 'Este recetario ya está al día.';

  @override
  String cookbookUpdateNewRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas nuevas',
      one: '1 receta nueva',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateChangedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas cambiadas',
      one: '1 receta cambiada',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateRemovedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas quitadas por el creador',
      one: '1 receta quitada por el creador',
    );
    return '$_temp0';
  }

  @override
  String get cookbookUpdateNewDetails => 'Nuevo título o descripción del creador';

  @override
  String get cookbookUpdateWillUpdate => 'Se actualiza a la nueva versión';

  @override
  String get cookbookUpdateYoursDiffers => 'Tu copia tiene cambios propios';

  @override
  String get cookbookUpdateKeepMine => 'Conservar la mía';

  @override
  String get cookbookUpdateUseNew => 'Usar la nueva versión';

  @override
  String get cookbookUpdateRemovedHint => 'Marca las que quieras mover a la papelera. Las demás se quedan en tu recetario.';

  @override
  String get cookbookUpdateApply => 'Actualizar recetario';

  @override
  String get cookbookUpdateSkip => 'Omitir esta actualización';

  @override
  String get cookbookUpdateApplying => 'Actualizando el recetario…';

  @override
  String cookbookUpdateDone(String name) {
    return '«$name» está al día';
  }

  @override
  String get cookbookUpdateFailed => 'No se pudo guardar la actualización. No se cambió nada en tu recetario.';

  @override
  String get widgetTodaysMealsTitle => 'Comidas de hoy';

  @override
  String get widgetTodaysMealsEmpty => 'Nada planificado para hoy';

  @override
  String get widgetTodaysMealsDescription => 'Las comidas planificadas para hoy. Toca una para abrir su receta.';

  @override
  String get widgetShoppingListTitle => 'Lista de compras';

  @override
  String get widgetShoppingListEmpty => 'Tu lista está vacía';

  @override
  String get widgetShoppingListDescription => 'Lo que te queda por comprar de tu lista de compras.';

  @override
  String get pantryCookTitle => '¿Qué puedo cocinar?';

  @override
  String get pantryCookHomeEmpty => 'Añade lo que tienes en la despensa y descubre qué recetas puedes cocinar';

  @override
  String get pantryCookHomeSetUp => 'Añadir productos';

  @override
  String get pantryCookHomeOpen => 'Ver recetas';

  @override
  String pantryCookHomeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listas ya',
      one: '1 lista ya',
      zero: 'Ninguna lista todavía',
    );
    return '$_temp0';
  }

  @override
  String pantryCookHomeFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A $count les faltan 1 o 2 cosas',
      one: 'A 1 le faltan 1 o 2 cosas',
    );
    return '$_temp0';
  }

  @override
  String pantryCookItemsInPantry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count productos en tu despensa',
      one: '1 producto en tu despensa',
      zero: 'Tu despensa está vacía',
    );
    return '$_temp0';
  }

  @override
  String pantryCookRecipesUsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas los usan',
      one: '1 receta los usa',
      zero: 'Ninguna receta los usa todavía',
    );
    return '$_temp0';
  }

  @override
  String get pantryCookEditPantry => 'Editar despensa';

  @override
  String get pantryCookEmptyTitle => '¿Qué tienes en la despensa?';

  @override
  String get pantryCookEmptyBody => 'Añade lo que tienes a mano y descubre qué recetas puedes cocinar ahora mismo y qué te falta para las demás.';

  @override
  String get pantryCookFilterAll => 'Todas';

  @override
  String get pantryCookFilterReady => 'Listas ya';

  @override
  String get pantryCookFilterFew => 'Faltan 1 o 2';

  @override
  String get pantryCookAllCourses => 'Todos los platos';

  @override
  String get pantryCookAllCookbooks => 'Todos los recetarios';

  @override
  String pantryCookCookbookCount(int count, int total) {
    return '$count de $total';
  }

  @override
  String get pantryCookNoResults => 'Ninguna receta usa tu despensa todavía';

  @override
  String get pantryCookNoResultsHint => 'Añade algunas cosas más que tengas para ver recetas aquí.';

  @override
  String get pantryCookNoFilterResults => 'Ninguna receta coincide con estos filtros';

  @override
  String pantryCookCovered(int covered, int total) {
    return '$covered de $total en tu despensa';
  }

  @override
  String get pantryCookMissingLabel => 'Falta:';

  @override
  String pantryCookHaveIt(String item) {
    return '¿Tienes $item? Toca para añadirlo a tu despensa';
  }

  @override
  String pantryCookMoreMissing(int count) {
    return '+$count más';
  }

  @override
  String get pantryCookAddMissing => 'Añadir lo que falta';

  @override
  String get pantryCookAddMissingTooltip => 'Añadir lo que falta a la lista de compras';

  @override
  String pantryCookAddedToPantry(String item) {
    return '$item añadido a tu despensa';
  }

  @override
  String get pantryCookRecentlyBought => 'Comprado recientemente';

  @override
  String get pantryCookAddAll => 'Añadir todo';

  @override
  String get pantryCookAlwaysHave => 'Siempre tengo';

  @override
  String get pantryCookAlwaysHaveHint => 'No cuentan en ninguna receta, así que nunca aparecen como faltantes.';

  @override
  String get pantryCookAddBasicHint => 'Añadir un básico';

  @override
  String get pantryCookPaletteSubtitle => 'Recetas que puedes cocinar con lo que tienes';

  @override
  String get pantryCookSeeRecipes => 'Ver qué puedo cocinar';

  @override
  String get dinnerTitle => '¿Qué hay de cenar?';

  @override
  String get dinnerShowOthers => 'Ver otras';

  @override
  String get dinnerPlannerSuggestions => 'Sugerencias';

  @override
  String get dinnerReasonAllInPantry => 'Todo en tu despensa';

  @override
  String dinnerReasonFavouriteWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Una favorita que no haces desde hace $weeks semanas',
      one: 'Una favorita que no haces desde hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonFavourite => 'Una de tus favoritas';

  @override
  String dinnerReasonMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo $count cosas por comprar',
      one: 'Solo 1 cosa por comprar',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonQuick(int minutes) {
    return 'Rápida: $minutes min';
  }

  @override
  String dinnerReasonLastMade(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Hecha hace $weeks semanas',
      one: 'Hecha hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonNotOpened(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Sin abrir desde hace $weeks semanas',
      one: 'Sin abrir desde hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonRated(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'Valorada con $stars estrellas',
      one: 'Valorada con 1 estrella',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonNew => 'Aún sin probar';

  @override
  String get dinnerReasonFromLibrary => 'De tus recetarios';

  @override
  String get pantryNowTitle => 'Tengo ahora';

  @override
  String get pantryNowHint => 'Lo que tienes ahora mismo. Después de la compra, vacíalo y añade lo que compraste.';

  @override
  String get pantryClearNow => 'Vaciar todo';

  @override
  String get pantryClearNowTitle => '¿Vaciar todo lo que tienes ahora?';

  @override
  String pantryClearNowMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se quitarán $count artículos. Tu lista Siempre tengo se queda.',
      one: 'Se quitará 1 artículo. Tu lista Siempre tengo se queda.',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadido hace $count días',
      one: 'Añadido ayer',
      zero: 'Añadido hoy',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadido hace $count semanas',
      one: 'Añadido hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Congelado hace $count días',
      one: 'Congelado ayer',
      zero: 'Congelado hoy',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Congelado hace $count semanas',
      one: 'Congelado hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String get pantryMoveToFreezer => 'Meter en el congelador';

  @override
  String get pantryTakeOutOfFreezer => 'Sacar del congelador';

  @override
  String get pantryMakeAlwaysHave => 'Pasar a Siempre tengo';

  @override
  String pantryMovedToAlwaysHave(String item) {
    return '$item pasó a Siempre tengo';
  }

  @override
  String get pantryFreezerSection => 'Congelador';

  @override
  String get pantryStillHaveTitle => '¿Todavía tienes esto?';

  @override
  String get pantryStillHaveHint => 'Seguramente ya se gastaron o se estropearon. Quédate con lo que aún tengas.';

  @override
  String get pantryKeep => 'Conservar';

  @override
  String get pantryRemoveThese => 'Quitar estos';

  @override
  String pantryItemsToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos por revisar',
      one: '1 artículo por revisar',
    );
    return '$_temp0';
  }

  @override
  String get pantryCommonButton => 'Añadir ingredientes comunes';

  @override
  String get pantryCommonTitle => 'Ingredientes comunes';

  @override
  String get pantryCommonHint => 'Marca lo que tienes en la cocina y añádelo todo de una vez.';

  @override
  String get pantryCommonAlwaysHint => 'Siempre tengo: nunca cuenta como faltante. Ideal para harina, especias y aceites.';

  @override
  String get pantryCommonNowHint => 'Tengo ahora: cuenta hasta que se acabe. Ideal para lo fresco.';

  @override
  String get pantryCommonSelectAll => 'Seleccionar todo';

  @override
  String get pantryCommonSelectNone => 'No seleccionar nada';

  @override
  String pantryCommonAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count ingredientes',
      one: 'Añadir 1 ingrediente',
      zero: 'Añadir',
    );
    return '$_temp0';
  }

  @override
  String pantryCommonAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredientes añadidos',
      one: '1 ingrediente añadido',
    );
    return '$_temp0';
  }

  @override
  String get pantryPackBaking => 'Harina y repostería';

  @override
  String get pantryPackSpices => 'Especias y condimentos';

  @override
  String get pantryPackHerbs => 'Hierbas secas';

  @override
  String get pantryPackOils => 'Aceites y vinagres';

  @override
  String get pantryPackSauces => 'Salsas y aderezos';

  @override
  String get pantryPackGrains => 'Arroz, cereales y pasta';

  @override
  String get pantryPackCanned => 'Latas y caldos';

  @override
  String get pantryPackFridge => 'Básicos de nevera';

  @override
  String get pantryPackFresh => 'Básicos frescos';

  @override
  String get pantryMoveToNow => 'Pasar a Tengo ahora';

  @override
  String get moreKitchen => 'Cocina';

  @override
  String get moreMyPantrySubtitle => 'Lo que tienes ahora y siempre tienes';

  @override
  String get faqPantryTitle => 'Cómo usar tu despensa';

  @override
  String get faqPantrySubtitle => 'Lleva la cuenta de lo que tienes y mira qué puedes cocinar';

  @override
  String get faqPantryStep1Title => 'Abre tu despensa';

  @override
  String get faqPantryStep1Desc => 'Toca Más en la parte inferior y luego Mi despensa. ¿Qué puedo cocinar? está justo encima, y también en la pantalla de inicio.';

  @override
  String get faqPantryStep2Title => 'Añade lo que tienes';

  @override
  String get faqPantryStep2Desc => 'Escribe lo que tienes y toca el visto. Añade varias cosas a la vez con comas, como huevos, leche, mantequilla.';

  @override
  String get faqPantryStep3Title => 'Añade ingredientes comunes';

  @override
  String get faqPantryStep3Desc => 'Toca Añadir ingredientes comunes y marca lo que tienes, o toca Seleccionar todo para un grupo entero. Elige Siempre tengo para lo que casi nunca se acaba, como harina y especias, o Tengo ahora para lo fresco.';

  @override
  String get faqPantryStep4Title => 'Tengo ahora y Siempre tengo';

  @override
  String get faqPantryStep4Desc => 'Tengo ahora es lo que tienes esta semana, con el día en que lo añadiste. Toca la chincheta para pasarlo a Siempre tengo, o el copo de nieve cuando va al congelador.';

  @override
  String get faqPantryStep4Tip => 'Lo que está en Siempre tengo nunca cuenta como faltante, así que las recetas que lo usan pueden estar listas.';

  @override
  String get faqPantryStep5Title => 'Después de la compra';

  @override
  String get faqPantryStep5Desc => 'Toca Vaciar todo y responde Sí, y luego añade lo que compraste. Tu lista Siempre tengo se queda igual.';

  @override
  String get faqPantryStep6Title => '¿Todavía tienes esto?';

  @override
  String get faqPantryStep6Desc => 'Pasado un tiempo, la app pregunta por lo fresco: unos 3 días para la carne y una semana para casi todas las verduras. Toca Conservar si aún lo tienes, o quítalo. Lo congelado dura unos 6 meses.';

  @override
  String get faqPantryStep7Title => 'Mira qué puedes cocinar';

  @override
  String get faqPantryStep7Desc => '¿Qué puedo cocinar? muestra tus recetas, primero las que puedes hacer ya. Toca Añadir lo que falta para ponerlo en tu lista de la compra.';

  @override
  String get faqPantryQTitle => '¿Qué diferencia hay entre Tengo ahora y Siempre tengo?';

  @override
  String get faqPantryQSubtitle => 'Las dos listas de tu despensa';

  @override
  String get faqPantryQAnswer => 'Tengo ahora es la comida que se gasta, como leche, huevos y carne. La app pregunta por ella pasado un tiempo, y puedes vaciarla después de la compra. Siempre tengo es para lo que casi nunca se acaba, como sal, harina, especias y aceite. Nunca cuenta como faltante y nunca se vacía.';

  @override
  String get pantryHowItWorks => 'Cómo funciona';

  @override
  String get shoppingPutAway => 'Guardar';

  @override
  String shoppingPutAwayDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos guardados en tu despensa',
      one: '1 artículo guardado en tu despensa',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPutAwayClear => 'Quitar de la lista';

  @override
  String get shoppingPutAwayNothing => 'Nada de lo marcado va a la despensa';

  @override
  String get guidesTipTitle => '¿Eres nuevo?';

  @override
  String get guidesTipBody => 'Guías cortas con imágenes muestran cómo funciona todo.';

  @override
  String get guidesTipOpen => 'Ver las guías';

  @override
  String get faqPlanTitle => 'Cómo planificar la semana y hacer la compra';

  @override
  String get faqPlanSubtitle => 'Planifica comidas, haz la lista y guarda la compra';

  @override
  String get faqPlanStep1Title => 'Abre el Planificador';

  @override
  String get faqPlanStep1Desc => 'Toca Planificador abajo. Elige un día arriba y toca Agregar comida.';

  @override
  String get faqPlanStep2Title => 'Elige la comida y las personas';

  @override
  String get faqPlanStep2Desc => 'Elige desayuno, almuerzo o cena e indica para cuántas personas cocinas, y luego toca una receta. La lista de la compra sigue el número de personas.';

  @override
  String get faqPlanStep3Title => 'Tu semana de un vistazo';

  @override
  String get faqPlanStep3Desc => 'Las comidas planificadas aparecen en su día con el número de raciones. Toca una para abrir la receta.';

  @override
  String get faqPlanStep4Title => 'Haz la lista de la compra';

  @override
  String get faqPlanStep4Desc => 'Toca Compras. Aparece todo lo que necesitan las recetas, y lo que ya está en tu despensa queda sin marcar. Toca Revisar y agregar.';

  @override
  String get faqPlanStep4Tip => 'Mantén tu despensa al día y la lista de la compra se acorta sola.';

  @override
  String get faqPlanStep5Title => 'Compra';

  @override
  String get faqPlanStep5Desc => 'La lista está ordenada por pasillos. Toca el círculo junto a un artículo cuando esté en el carro.';

  @override
  String get faqPlanStep6Title => 'Guárdalo';

  @override
  String get faqPlanStep6Desc => 'En casa, toca Guardar sobre los artículos marcados. La comida pasa a tu despensa con la fecha de hoy.';

  @override
  String get faqPlanStep7Title => 'Vacía la lista';

  @override
  String get faqPlanStep7Desc => 'Toca Quitar de la lista en el mensaje para quitar los marcados, o Eliminar marcados más tarde.';

  @override
  String get faqCommTitle => 'Cómo conseguir libros de recetas de la comunidad';

  @override
  String get faqCommSubtitle => 'Descarga libros de recetas gratis y comparte los tuyos';

  @override
  String get faqCommStep1Title => 'Abre Comunidad';

  @override
  String get faqCommStep1Desc => 'Toca Comunidad abajo y luego Libros de recetas para ver libros completos en vez de recetas sueltas.';

  @override
  String get faqCommStep2Title => 'Descarga un libro';

  @override
  String get faqCommStep2Desc => 'Abre un libro y toca Descargar las recetas. Toca Seleccionar recetas individuales si solo quieres algunas.';

  @override
  String get faqCommStep2Tip => 'Cuando el autor mejora un libro que descargaste, la app te ofrece la nueva versión y conserva tus propios cambios.';

  @override
  String get faqCommStep3Title => 'Elige dónde va';

  @override
  String get faqCommStep3Desc => 'Toca la flecha junto a la descarga para guardarlo como Nuevo libro de recetas o añadirlo a un Libro existente.';

  @override
  String get faqCommStep4Title => 'Míralo antes de descargar';

  @override
  String get faqCommStep4Desc => 'Toca una receta para echar un vistazo, o Ver receta completa para verla entera.';

  @override
  String get faqCommStep5Title => 'Comparte los tuyos';

  @override
  String get faqCommStep5Desc => 'Toca Publicar para compartir uno de tus libros o recetas con todos. Tienes que haber iniciado sesión.';

  @override
  String get bulkNutritionAction => 'Calcular nutrición';

  @override
  String get bulkNutritionCookbookSubtitle => 'Completa la información nutricional de las recetas de este recetario';

  @override
  String get bulkNutritionAllCookbooks => 'Todos tus recetarios';

  @override
  String get bulkNutritionLibraryTitle => 'Calcular la nutrición de todas las recetas';

  @override
  String get bulkNutritionLibrarySubtitle => 'Completa la información nutricional en todos tus recetarios';

  @override
  String bulkNutritionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas aún no tienen información nutricional',
      one: '1 receta aún no tiene información nutricional',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas ya tienen información nutricional',
      one: '1 receta ya tiene información nutricional',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de ellas se introdujeron a mano o venían con la receta',
      one: '1 de ellas se introdujo a mano o venía con la receta',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoRecipes => 'No hay recetas que calcular.';

  @override
  String get bulkNutritionOnlyMissing => 'Solo recetas sin información nutricional';

  @override
  String get bulkNutritionOnlyMissingHint => 'La información que ya existe se queda como está.';

  @override
  String get bulkNutritionAll => 'Todas las recetas';

  @override
  String get bulkNutritionAllHint => 'Vuelve a calcular cada receta y reemplaza su información nutricional, también la introducida a mano.';

  @override
  String bulkNutritionProgress(int current, int total) {
    return 'Calculando la receta $current de $total';
  }

  @override
  String get bulkNutritionStop => 'Detener';

  @override
  String get bulkNutritionStopped => 'Detenido. Las recetas calculadas hasta ahora se han guardado.';

  @override
  String bulkNutritionCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas calculadas',
      one: '1 receta calculada',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas omitidas',
      one: '1 receta omitida',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExternalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Incluye $count subrecetas de otros recetarios',
      one: 'Incluye 1 subreceta de otro recetario',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionLowMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count recetas se reconoció menos del 70 % de los ingredientes',
      one: 'En 1 receta se reconoció menos del 70 % de los ingredientes',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionNotCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas no se pudieron calcular',
      one: '1 receta no se pudo calcular',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoIngredients => 'Sin ingredientes';

  @override
  String get bulkNutritionNoMatch => 'No se reconoció ningún ingrediente';

  @override
  String get pressBackAgainToExit => 'Vuelve a pulsar atrás para salir';

  @override
  String get mealPlanNextWeekend => 'Próximo Fin de Semana';

  @override
  String shoppingAlreadyPlanned(String when) {
    return 'Ya está en tu plan de comidas: $when';
  }

  @override
  String get communityPreviewViewFullRecipe => 'Ver receta completa';

  @override
  String plannerDateRange(String start, String end) {
    return 'Del $start al $end';
  }

  @override
  String clearWeekRangeWarning(String start, String end) {
    return 'Esto eliminará todas las comidas planificadas del $start al $end. No se puede deshacer.';
  }

  @override
  String shoppingDeleteSharedListConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esta lista está compartida con $count personas. Si la eliminas, dejará de sincronizarse para todos.',
      one: 'Esta lista está compartida con 1 persona. Si la eliminas, dejará de sincronizarse para todos.',
    );
    return '$_temp0';
  }

  @override
  String pantryCookFromPantry(String items) {
    return 'De tu despensa: $items';
  }

  @override
  String pantryCookLineFrom(String ingredient, String items) {
    return '$ingredient: $items';
  }

  @override
  String get cookingStopTimer => 'Detener temporizador';

  @override
  String cookingStartTimerFor(String duration) {
    return 'Iniciar un temporizador de $duration';
  }

  @override
  String durationSeconds(int count) {
    return '$count s';
  }

  @override
  String get notifChannelCookingTimers => 'Temporizadores de cocina';

  @override
  String get notifChannelCookingTimersDesc => 'Cuando termina un temporizador del modo cocina';

  @override
  String get communityFollowFailed => 'No se pudo cambiar a quién sigues. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get communityPublishPhotosUnsupported => 'Algunas fotos tienen un formato que este dispositivo no puede leer (como HEIC), así que se omitieron en:';

  @override
  String get communityPublishIncludeNotes => 'Incluir mis notas';

  @override
  String get communityPublishIncludeNotesSubtitle => 'Publica las notas que escribiste en cada receta. Tus propias valoraciones con estrellas nunca se publican.';

  @override
  String get publicationsUpdateAllConfirmBody => 'Cada una recibe las recetas de su libro en este dispositivo. Las fotos solo van a las que se publicaron con fotos, y tus notas solo donde elegiste incluirlas. Se conservan las valoraciones y las descargas.';

  @override
  String get communityRepublishDetailsNotSaved => 'Las recetas se actualizaron, pero no se guardaron el nuevo título, la descripción ni las etiquetas. Inténtalo de nuevo desde Mis Publicaciones.';

  @override
  String get communityRepublishDetailsUnavailable => 'No se pudieron cargar el título, la descripción y las etiquetas de la publicación, así que se quedan como están. Las recetas se actualizan igualmente.';

  @override
  String get communitySaveRecipeFailed => 'No se pudo guardar la receta. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get communityRecipeNoLongerAvailable => 'Esta receta ya no está disponible en la Comunidad.';

  @override
  String get communityLoadFailed => 'No se pudo cargar. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get cookbookUpdateSourceGone => 'Este recetario ya no está disponible en la Comunidad, así que no hay nada que actualizar. Tu copia se queda como está.';

  @override
  String get communityDownloadSelectionChanged => 'El creador acaba de cambiar este recetario. Revisa tu selección e inténtalo de nuevo.';

  @override
  String get communityReportFailed => 'No se pudo enviar el informe. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String shareLinkPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El enlace no incluye $count fotos que tardaron demasiado en subirse.',
      one: 'El enlace no incluye 1 foto que tardó demasiado en subirse.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkFailedTitle => 'No se pudo crear el enlace';

  @override
  String get shareLinkFailedBody => 'Comprueba tu conexión e inténtalo de nuevo, o comparte la receta como texto.';

  @override
  String get shareLinkShareAsText => 'Compartir como texto';

  @override
  String get shareCookbookTooLarge => 'Este recetario es demasiado grande para un enlace de un solo uso. Comparte sus recetas de una en una o publica el recetario en la Comunidad.';

  @override
  String get nutriSheetAmountNotWeighed => 'revisar la cantidad';

  @override
  String get nutriSheetLookupFailed => 'No se pudo consultar';

  @override
  String get fileImportEmpty => 'Este archivo está vacío.';

  @override
  String get fileImportUnsupported => 'Este tipo de archivo no es compatible.';

  @override
  String get fileImportNotText => 'Este archivo está dañado o no es un archivo de texto.';

  @override
  String get fileImportRichText => 'Este documento no contiene texto. Guarda la receta como texto sin formato y vuelve a intentarlo.';

  @override
  String get fileImportUnknownXml => 'Este archivo XML no es una exportación de recetas que la app pueda leer.';

  @override
  String get fileImportDamagedZip => 'Este archivo ZIP está dañado o incompleto. Vuelve a exportarlo e inténtalo de nuevo.';

  @override
  String get fileImportOwnBackup => 'Esta es una copia de seguridad de Recipe Spellbook. Restáurala desde Ajustes, Importar Datos.';

  @override
  String fileImportDamaged(String app) {
    return 'Este archivo de $app está dañado o incompleto. Vuelve a exportarlo e inténtalo de nuevo.';
  }

  @override
  String fileImportNoRecipes(String app) {
    return 'Este archivo no contiene recetas de $app.';
  }

  @override
  String get fileImportTooLarge => 'Este archivo descomprimido ocupa más de lo que la app puede leer de una vez. Exporta menos recetas a la vez y vuelve a intentarlo.';

  @override
  String importPdfRecipeNumbered(String name, int number) {
    return '$name, receta $number';
  }

  @override
  String get aiImportPasteFirst => 'Primero pega o carga la respuesta de la IA.';

  @override
  String aiImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas importadas.',
      one: '$count receta importada.',
    );
    return '$_temp0';
  }

  @override
  String aiImportErrInRecipe(int number, String problem) {
    return 'Receta $number: $problem';
  }

  @override
  String get aiImportErrNoRecipes => 'No se encontraron recetas. La respuesta necesita al menos una receta.';

  @override
  String get aiImportErrInvalidJson => 'Esto no es un JSON de receta válido. Comprueba que se copió la respuesta completa.';

  @override
  String get aiImportErrCutOff => 'Hay un corchete que se abre y nunca se cierra. Puede que la respuesta esté cortada.';

  @override
  String aiImportErrOutsideBrackets(String field) {
    return '\"$field\" está fuera de los corchetes de una receta. Puede que falte un corchete o unas comillas, o es un comentario que hay que quitar.';
  }

  @override
  String aiImportErrBlockUnreadable(int block, int count) {
    return 'No se pudo leer el bloque $block de $count. Puede que falte un corchete o unas comillas.';
  }

  @override
  String get aiImportErrMissingTitle => 'Falta el campo \"title\".';

  @override
  String get aiImportErrMissingIngredients => 'Falta la lista \"ingredients\".';

  @override
  String get aiImportErrNoIngredients => 'La lista \"ingredients\" está vacía. Una receta necesita al menos un ingrediente.';

  @override
  String aiImportErrIngredientInvalid(int number) {
    return 'El ingrediente $number no es un objeto válido.';
  }

  @override
  String aiImportErrIngredientNoName(int number) {
    return 'El ingrediente $number no tiene \"name\".';
  }

  @override
  String get aiImportErrMissingSteps => 'Falta la lista \"steps\".';

  @override
  String get aiImportErrNoSteps => 'La lista \"steps\" está vacía. Una receta necesita al menos un paso.';

  @override
  String aiImportErrStepInvalid(int number) {
    return 'El paso $number no es un objeto válido.';
  }

  @override
  String aiImportErrStepNoInstruction(int number) {
    return 'El paso $number no tiene \"instruction\".';
  }

  @override
  String get barcodeDataSource => 'Datos de Open Food Facts (aportados por la comunidad)';

  @override
  String barcodeDataUpdated(String date) {
    return 'actualizado: $date';
  }

  @override
  String get barcodeRecordIncomplete => 'Este registro parece incompleto. Puede que falten datos o estén desactualizados.';

  @override
  String get importGuidePopularTag => 'POPULAR';

  @override
  String get importGuideOpenInApp => 'Abrir en Recipe Spellbook';

  @override
  String get importGuideReviewImport => 'Revisar e importar';

  @override
  String get importGuideExportRecipes => 'Exportar recetas';

  @override
  String importGuideOpenApp(String app) {
    return 'Abre $app';
  }

  @override
  String importGuideExportAs(String format) {
    return 'Exportar como $format';
  }

  @override
  String importGuideGoToSite(String site) {
    return 'Ve a $site';
  }

  @override
  String importGuidePickFile(String file) {
    return 'Abre Recipe Spellbook, toca +, elige «Importar un archivo» y selecciona el archivo $file.';
  }

  @override
  String importGuideOpenSettings(String app) {
    return 'Abre $app y ve a Ajustes.';
  }

  @override
  String importGuideLogIn(String app) {
    return 'Inicia sesión en tu instancia de $app desde un ordenador.';
  }

  @override
  String get importGuidePaprikaSubtitle => 'Importa todas las recetas de Paprika 3 con fotos';

  @override
  String get importGuidePaprikaStep1 => 'Abre Paprika 3 en tu dispositivo. Ve a Ajustes o al menú Archivo.';

  @override
  String get importGuidePaprikaStep2Title => 'Exportar todas las recetas';

  @override
  String get importGuidePaprikaStep2 => 'Toca \"Export\" y elige \"Paprika Export Format\" (.paprikarecipes). Así se crea un archivo con todas tus recetas y fotos.';

  @override
  String get importGuidePaprikaStep2Tip => 'En iOS/Android: Ajustes > Export. En el ordenador: Archivo > Export.';

  @override
  String get importGuidePaprikaStep4 => 'Revisa tus recetas, desmarca las que no quieras y toca Importar. Las fotos se incluyen automáticamente.';

  @override
  String get importGuideMelaSubtitle => 'Importa recetas del gestor de recetas Mela';

  @override
  String get importGuideMelaStep2 => 'Toca \"Export\" y elige exportar todas las recetas. Así se crea un archivo .melarecipes.';

  @override
  String get importGuideMelaStep2Tip => 'También puedes compartir recetas sueltas como archivos .melarecipe.';

  @override
  String get importGuideMelaStep4 => 'Revisa e importa tus recetas. Las categorías se convierten en etiquetas.';

  @override
  String get importGuideCroutonSubtitle => 'Importa recetas de la app Crouton';

  @override
  String get importGuideCroutonStep2Title => 'Exportar datos';

  @override
  String get importGuideCroutonStep2 => 'Toca \"Export\" para crear un archivo .crumb con todas tus recetas.';

  @override
  String get importGuideCroutonStep4 => 'Revisa tus recetas e impórtalas. Se conservan las secciones de ingredientes.';

  @override
  String get importGuideRecipeKeeperSubtitle => 'Importa desde Recipe Keeper (ZIP o HTML)';

  @override
  String get importGuideRecipeKeeperStep1 => 'Abre Recipe Keeper y ve a Ajustes > Export.';

  @override
  String get importGuideRecipeKeeperStep2 => 'Elige \"Export as ZIP\" o \"Export as HTML\". El formato ZIP incluye las fotos.';

  @override
  String get importGuideRecipeKeeperStep2Tip => 'Se recomienda exportar en ZIP. Incluye todas las fotos de tus recetas.';

  @override
  String get importGuideRecipeKeeperStep3 => 'Abre Recipe Spellbook, toca +, elige «Importar un archivo» y selecciona el archivo ZIP / HTML.';

  @override
  String get importGuideRecipeKeeperStep4 => 'Todas las recetas se detectan automáticamente. Revísalas e impórtalas con fotos.';

  @override
  String get importGuideCopyMeThatSubtitle => 'Importa desde la exportación HTML de CopyMeThat';

  @override
  String get importGuideCopyMeThatStep1 => 'Inicia sesión en CopyMeThat.com desde tu ordenador.';

  @override
  String get importGuideCopyMeThatStep2 => 'Ve a Settings > Export y descarga el archivo HTML con todas tus recetas.';

  @override
  String get importGuideCopyMeThatStep4 => 'Todas las recetas del archivo HTML se leen y quedan listas para importar.';

  @override
  String get importGuideMealieSubtitle => 'Importa desde Mealie, el gestor de recetas autoalojado';

  @override
  String get importGuideMealieStep2 => 'Ve a Admin > Backups y crea una copia nueva. Descarga la exportación JSON.';

  @override
  String get importGuideMealieStep2Tip => 'También puedes exportar recetas sueltas en JSON desde la página de la receta.';

  @override
  String get importGuideMealieStep4 => 'Los datos de recetas de Mealie están bien estructurados. Todos los campos se importan con precisión.';

  @override
  String get importGuideTandoorSubtitle => 'Importa desde Tandoor Recipes';

  @override
  String get importGuideTandoorStep2 => 'Ve a Admin > Export. Selecciona tus recetas y descárgalas en JSON.';

  @override
  String get importGuideTandoorStep4 => 'Se conservan las palabras clave y los detalles de los ingredientes. Revisa e importa.';

  @override
  String get importGuideCookmateSubtitle => 'Importa desde la exportación .mcb de Cookmate';

  @override
  String get importGuideCookmateStep1 => 'Abre Cookmate (antes \"My CookBook\") y ve a Ajustes.';

  @override
  String get importGuideCookmateStep2 => 'Toca Export y elige el formato .mcb. Incluye recetas y fotos.';

  @override
  String get importGuideCookmateStep4 => 'Se importan todas las recetas con sus categorías y fotos.';

  @override
  String get importGuidePlanToEatSubtitle => 'Importa desde la exportación CSV de Plan to Eat';

  @override
  String get importGuidePlanToEatStep1 => 'Inicia sesión en tu cuenta de Plan to Eat desde un ordenador.';

  @override
  String get importGuidePlanToEatStep2 => 'Ve a Settings > Export Data y descarga tus recetas como archivo CSV.';

  @override
  String get importGuidePlanToEatStep4 => 'Se leen todas las columnas: título, ingredientes, preparación, etiquetas, tiempos y más.';

  @override
  String get importGuideMasterCookSubtitle => 'Importa archivos .mxp de MasterCook';

  @override
  String get importGuideMasterCookStep1 => 'Abre MasterCook y selecciona las recetas que quieres exportar.';

  @override
  String get importGuideMasterCookStep2 => 'Ve a Archivo > Export y elige el formato .mxp.';

  @override
  String get importGuideMasterCookStep4 => 'El formato de ancho fijo se lee automáticamente. Revisa e importa tus recetas.';

  @override
  String get importGuideMealMasterSubtitle => 'Importa archivos .mmf de Meal-Master';

  @override
  String get importGuideMealMasterStep1Title => 'Busca tus archivos';

  @override
  String get importGuideMealMasterStep1 => 'Busca tus archivos .mmf o .mk de Meal-Master en tu ordenador.';

  @override
  String get importGuideMealMasterStep2Tip => 'Un archivo de Meal-Master puede contener cientos de recetas.';

  @override
  String get importGuideMealMasterStep3 => 'Se leen todas las recetas del archivo. Se admiten ingredientes en dos columnas.';

  @override
  String get importGuideCooklangSubtitle => 'Importa archivos de recetas .cook de Cooklang';

  @override
  String get importGuideCooklangStep1Title => 'Busca tus archivos .cook';

  @override
  String get importGuideCooklangStep1 => 'Busca tus archivos de recetas de Cooklang. Son archivos de texto sin formato con la extensión .cook.';

  @override
  String get importGuideCooklangStep2Tip => 'Las marcas de Cooklang (@ingredientes, #utensilios, ~temporizadores) se leen automáticamente.';

  @override
  String get importGuideCooklangStep3 => 'Los ingredientes se extraen de las marcas y los pasos se presentan como texto legible.';

  @override
  String get importGuideLivingCookbookSubtitle => 'Importa archivos .fdx de Living Cookbook';

  @override
  String get importGuideLivingCookbookStep1 => 'Abre Living Cookbook y ve a Archivo > Export.';

  @override
  String get importGuideLivingCookbookStep2 => 'Elige el formato FDX (Food Data Exchange) y exporta tus recetas.';

  @override
  String get importGuideLivingCookbookStep4 => 'Los datos XML se convierten en recetas ordenadas con ingredientes y pasos.';

  @override
  String get importGuideSamsungFoodSubtitle => 'Importa desde la exportación JSON de Samsung Food';

  @override
  String get importGuideSamsungFoodStep1Title => 'Solicita tus datos';

  @override
  String get importGuideSamsungFoodStep1 => 'Abre la app o la web de Samsung Food y ve a Settings > Privacy > Download My Data.';

  @override
  String get importGuideSamsungFoodStep2Title => 'Descarga la exportación';

  @override
  String get importGuideSamsungFoodStep2 => 'Recibirás un enlace de descarga (puede tardar un poco). Descarga el archivo JSON.';

  @override
  String get importGuideSamsungFoodStep2Tip => 'Si antes usabas Whisk, el formato es el mismo.';

  @override
  String get importGuideSamsungFoodStep4 => 'Los datos de recetas de Samsung Food se leen y quedan listos para importar.';

  @override
  String get communityPublishDailyLimitReached => 'Has alcanzado el límite diario de subida de fotos. Inténtalo mañana.';

  @override
  String communityPublishPhotosDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'El servidor no conservó $count fotos, así que quedaron fuera. Se enviarán de nuevo en la próxima actualización.',
      one: 'El servidor no conservó 1 foto, así que quedó fuera. Se enviará de nuevo en la próxima actualización.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreNoFile => 'No se seleccionó ningún archivo.';

  @override
  String get backupRestoreTooLarge => 'Este respaldo se descomprime en más de lo que la app puede manejar, así que no se importó nada. Puede estar dañado.';

  @override
  String get backupRestoreNothing => 'No hay nada que importar.';

  @override
  String backupRestoreImported(String items) {
    return 'Importado: $items';
  }

  @override
  String backupRestoreCookbooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetarios',
      one: '1 recetario',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas',
      one: '1 receta',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreShoppingLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listas de compras',
      one: '1 lista de compras',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreMealPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comidas planificadas',
      one: '1 comida planificada',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiquetas',
      one: '1 etiqueta',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count duplicados omitidos)',
      one: '(1 duplicado omitido)',
    );
    return '$_temp0';
  }

  @override
  String importPreviewOwnExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exportación de Recipe Spellbook ($count recetas)',
      one: 'Exportación de Recipe Spellbook (1 receta)',
    );
    return '$_temp0';
  }

  @override
  String get barcodeNovaUnprocessed => 'Sin procesar';

  @override
  String get barcodeNovaProcessedIngredients => 'Ingredientes procesados';

  @override
  String get barcodeNovaProcessedFood => 'Alimento procesado';

  @override
  String get barcodeNovaUltraProcessed => 'Ultraprocesado';

  @override
  String get barcodeScoreUnknown => 'Desconocido';

  @override
  String get barcodeNutriScoreExcellent => 'Excelente';

  @override
  String get barcodeNutriScoreGood => 'Bueno';

  @override
  String get barcodeNutriScoreAverage => 'Regular';

  @override
  String get barcodeNutriScorePoor => 'Deficiente';

  @override
  String get barcodeNutriScoreBad => 'Malo';

  @override
  String get barcodeAdditives => 'Aditivos';

  @override
  String barcodeAdditivesFound(int count) {
    return 'Encontrados: $count';
  }

  @override
  String barcodeAdditivesCaution(int count) {
    return 'Precaución: $count';
  }

  @override
  String barcodeAdditivesModerate(int count) {
    return 'Moderado: $count';
  }

  @override
  String get barcodeAdditiveNotInDatabase => 'No está en la base de datos';

  @override
  String get shoppingSharedCanTick => 'Lista compartida: puedes marcar artículos, pero no añadirlos ni quitarlos';

  @override
  String get shoppingSharedViewOnly => 'Lista compartida: solo lectura';

  @override
  String shoppingImportedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count artículos',
      one: 'Se importó 1 artículo',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportWrongFile => 'Este archivo no es una lista de compras exportada de Recipe Spellbook.';

  @override
  String get groceryInstacartStores => 'Costco, Publix, Safeway, Aldi, Sprouts y más de 1500 tiendas';

  @override
  String get groceryKrogerStores => 'Kroger, Fred Meyer, Ralphs, Harris Teeter y más';

  @override
  String get webImportBlocked => 'El sitio bloqueó nuestra solicitud. Copia el texto de la receta y pégalo en su lugar.';

  @override
  String get webImportRateLimited => 'El sitio está rechazando solicitudes por ahora. Inténtalo de nuevo en un minuto.';

  @override
  String webImportSiteError(int code) {
    return 'El sitio tiene problemas en este momento (HTTP $code). Inténtalo más tarde.';
  }

  @override
  String webImportHttpError(int code) {
    return 'No se pudo cargar la página (HTTP $code).';
  }

  @override
  String webImportNotAWebPage(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pdf': 'No se encontró ninguna receta: ese enlace es un PDF, no una página web.',
        'image': 'No se encontró ninguna receta: ese enlace es una imagen, no una página web.',
        'video': 'No se encontró ninguna receta: ese enlace es un video, no una página web.',
        'audio': 'No se encontró ninguna receta: ese enlace es un archivo de audio, no una página web.',
        'zip': 'No se encontró ninguna receta: ese enlace es un archivo ZIP, no una página web.',
        'other': 'No se encontró ninguna receta: ese enlace es un archivo, no una página web.',
      },
    );
    return '$_temp0';
  }

  @override
  String get webImportPageTooLarge => 'No se encontró ninguna receta: esa página es demasiado grande para leerla.';

  @override
  String webImportUnreadableEncoding(String charset) {
    return 'Esa página usa una codificación de texto ($charset) que esta app no puede leer.';
  }

  @override
  String get webImportNoRecipeInVideo => 'No se encontró ninguna receta en la descripción de ese video.';

  @override
  String get webImportTimedOut => 'El sitio web tardó demasiado en responder. Inténtalo más tarde.';

  @override
  String pantryCookOptionalMissing(String items) {
    return 'Opcional: $items';
  }

  @override
  String pantryCookRecipesInCookbookUsing(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas de $cookbook los usan',
      one: '1 receta de $cookbook los usa',
      zero: 'Ninguna receta de $cookbook los usa todavía',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeScreen => 'Pantalla de inicio';

  @override
  String get settingsHomeScreenSubtitle => 'Elige qué aparece en Inicio';

  @override
  String get homeSettingsIntro => 'Desactiva lo que no uses para mantener Inicio ordenado. El saludo, la barra de búsqueda y el botón de añadir siempre se quedan.';

  @override
  String get homeSettingsGroupPlanning => 'Planificación';

  @override
  String get homeSettingsGroupTips => 'Consejos y recordatorios';

  @override
  String get homeSectionLibraryChips => 'Accesos directos';

  @override
  String get homeSectionLibraryChipsDesc => 'Todas las recetas, Favoritos y Recetarios bajo la barra de búsqueda';

  @override
  String get homeSectionNextSevenDaysDesc => 'Las comidas que planeaste para la próxima semana';

  @override
  String get homeSectionShoppingList => 'Lista de la compra';

  @override
  String get homeSectionShoppingListDesc => 'Cuánto falta por comprar';

  @override
  String get homeSectionWhatCanIMakeDesc => 'Cuántas recetas cubre tu despensa';

  @override
  String get homeSectionDinnerDesc => 'Algunas ideas para cenar, cada una con su motivo';

  @override
  String get homeSectionJumpBackInDesc => 'Comidas de hoy, recetas fijadas y vistas recientemente';

  @override
  String get homeSectionFavoritesDesc => 'Tus recetas favoritas en una fila';

  @override
  String get homeSectionBrowse => 'Platos y categorías';

  @override
  String get homeSectionBrowseDesc => 'Explora el recetario por plato y categoría';

  @override
  String get homeSectionCookbooksDesc => 'Tu estantería de recetarios, para cambiar con un toque';

  @override
  String get homeSectionCravingDesc => 'Sugiere una receta según tu antojo';

  @override
  String get homeSectionGuides => 'Aviso de guías';

  @override
  String get homeSectionGuidesDesc => '¿Eres nuevo? Una tarjeta con las guías, hasta que la cierres';

  @override
  String get homeSectionBackup => 'Recordatorio de copia de seguridad';

  @override
  String get homeSectionBackupDesc => 'Un aviso cuando la sincronización en la nube está desactivada y las recetas no tienen copia';

  @override
  String get homeSectionCookbookUpdates => 'Actualizaciones de recetarios';

  @override
  String get homeSectionCookbookUpdatesDesc => 'Un aviso cuando un recetario de la Comunidad tiene una actualización';

  @override
  String get homeJumpBackInMeals => 'Comidas planificadas para hoy';

  @override
  String get homeJumpBackInPinned => 'Recetas fijadas';

  @override
  String get homeJumpBackInRecent => 'Recetas vistas recientemente';

  @override
  String get homeJumpBackInRecentCount => 'Cuántas recetas recientes mostrar';

  @override
  String get homeEditHomeScreen => 'Editar pantalla de inicio';

  @override
  String get homeAllSectionsHidden => 'Todas las secciones de Inicio están desactivadas.';

  @override
  String get cookbookPdfAction => 'Imprimir o guardar como PDF';

  @override
  String get cookbookPdfSubtitle => 'Portada, índice y todas las recetas, listo para imprimir o compartir';

  @override
  String get cookbookPdfIncludePhotos => 'Incluir fotos';

  @override
  String get cookbookPdfPhotosHint => 'Sin fotos, el archivo es más pequeño y gasta menos tinta.';

  @override
  String get cookbookPdfPageSize => 'Tamaño de página';

  @override
  String get cookbookPdfLetter => 'Carta';

  @override
  String get cookbookPdfA4 => 'A4';

  @override
  String get cookbookPdfMake => 'Crear PDF';

  @override
  String get cookbookPdfPreparing => 'Preparando las recetas';

  @override
  String cookbookPdfProgress(int current, int total) {
    return 'Añadiendo la receta $current de $total';
  }

  @override
  String get cookbookPdfFinishing => 'Uniendo las páginas';

  @override
  String get cookbookPdfReady => 'Tu PDF está listo';

  @override
  String cookbookPdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String cookbookPdfLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron añadir $count recetas.',
      one: 'No se pudo añadir 1 receta.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookPdfFailed => 'No se pudo crear el PDF. Inténtalo de nuevo.';

  @override
  String get cookbookPdfNoRecipes => 'Este libro de cocina aún no tiene recetas.';

  @override
  String get cookbookPdfContents => 'Índice';

  @override
  String get cookbookPdfOtherRecipes => 'Otras recetas';

  @override
  String printLabelServes(String servings) {
    return 'Porciones: $servings';
  }

  @override
  String get prepRemindersName => 'Recordatorios de preparación';

  @override
  String get prepRemindersDesc => 'La tarde antes de una comida planificada: qué sacar del congelador, poner en remojo o marinar';

  @override
  String get prepReminderTitle => 'Prepara lo de mañana';

  @override
  String prepReminderThaw(String items, String recipe) {
    return 'Para $recipe: saca del congelador $items.';
  }

  @override
  String prepReminderSoak(String items, String recipe) {
    return 'Para $recipe: pon en remojo $items.';
  }

  @override
  String prepReminderMarinate(String items, String recipe) {
    return 'Para $recipe: deja marinar $items.';
  }

  @override
  String prepReminderAhead(String recipe) {
    return '$recipe necesita preparación previa. Revisa la receta esta noche.';
  }

  @override
  String prepReminderItems(String items, String last) {
    return '$items y $last';
  }

  @override
  String prepReminderMore(int count) {
    return '+$count más';
  }

  @override
  String get prepReminderTime => 'Hora del recordatorio';

  @override
  String get plannerPrepAhead => 'Preparar el día antes';

  @override
  String get translateRecipe => 'Traducir receta';

  @override
  String translateToLanguage(String language) {
    return 'Traducir a $language';
  }

  @override
  String get translatingRecipe => 'Traduciendo...';

  @override
  String translatedToLanguage(String language) {
    return 'Traducido a $language';
  }

  @override
  String get showOriginal => 'Ver original';

  @override
  String get chooseLanguage => 'Elegir idioma';

  @override
  String get saveTranslation => 'Guardar traducción';

  @override
  String get saveTranslationConfirmTitle => '¿Guardar traducción?';

  @override
  String saveTranslationConfirmMessage(String language) {
    return 'La receta de tu biblioteca cambia a la traducción ($language). El texto original se conserva y puedes volver a él.';
  }

  @override
  String get translationSaved => 'Traducción guardada en la receta';

  @override
  String get translationFailed => 'No se pudo traducir la receta. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String recipeTimePrep(String time) {
    return '$time de preparación';
  }

  @override
  String recipeTimeCook(String time) {
    return '$time de cocción';
  }

  @override
  String get cookingNextStep => 'Siguiente paso';

  @override
  String cookingUpNext(String step) {
    return 'Después: $step';
  }

  @override
  String get homeChangeMeal => 'Cambiar comida';

  @override
  String get homeStartCooking => 'Cocinar';

  @override
  String get yesterday => 'Ayer';

  @override
  String get browseShowEmpty => 'Mostrar las vacías';

  @override
  String get browseHideEmpty => 'Ocultar las vacías';

  @override
  String get uncategorizedHint => 'Toca una sugerencia para clasificar una receta.';

  @override
  String cookbookOpenNow(String count) {
    return '$count, abierto ahora';
  }

  @override
  String get searchInPantry => 'En mi despensa';

  @override
  String get addSheetPhoto => 'Escanear una página o foto';

  @override
  String get addSheetPhotoSub => 'Impresa o manuscrita';

  @override
  String get addSheetText => 'Pegar el texto de la receta';

  @override
  String get addSheetTextSub => 'De notas, correo o un chat';

  @override
  String get addSheetFile => 'Importar un archivo';

  @override
  String get addSheetFileSub => 'De otra app de recetas o una copia';

  @override
  String get addSheetWrite => 'Escribirla tú mismo';

  @override
  String get addSheetPaste => 'Pegar';

  @override
  String get editChangePhoto => 'Cambiar foto';

  @override
  String get editChangeCover => 'Cambiar portada';

  @override
  String get addBarIngredient => 'Ingrediente';

  @override
  String get addBarStep => 'Paso';

  @override
  String get stepPhoto => 'Foto';

  @override
  String get editAllAsText => 'Editar todo como texto';

  @override
  String countFollowers(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString seguidores',
      one: '1 seguidor',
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
      other: 'valorado con $rating por $countString personas',
      one: 'valorado con $rating por 1 persona',
    );
    return '$_temp0';
  }

  @override
  String communityRatedShort(String rating) {
    return 'Valoración: $rating';
  }

  @override
  String communityPublishedTotal(int count, String saves) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicaciones, $saves en total',
      one: '1 publicación, $saves en total',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishLatest => 'Publicar tus últimos cambios';

  @override
  String get communityChooseSome => 'Elegir algunas';

  @override
  String communitySaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar las $count recetas',
      one: 'Guardar esta receta',
    );
    return '$_temp0';
  }

  @override
  String get communitySaveToMine => 'Guardar en mis recetas';

  @override
  String communityPublishStep(int current, int total) {
    return 'Paso $current de $total.';
  }

  @override
  String get communityPublishPick => 'Elige un recetario para compartir.';

  @override
  String get communityPublishCheck => 'Revisa cómo se verá.';

  @override
  String communityReadyToPublish(String recipes) {
    return '$recipes, listo para publicar';
  }

  @override
  String get communityNeedsMore => 'Faltan recetas';

  @override
  String communityNeedsMoreHint(int count) {
    return 'Un recetario necesita al menos $count.';
  }

  @override
  String communityAddMore(int count) {
    return 'Añadir $count más';
  }

  @override
  String get communityPublishSnapshot => 'Los demás reciben una copia tal como está hoy. Puedes publicar cambios más adelante.';

  @override
  String get settingsGroupLook => 'Aspecto y texto';

  @override
  String get settingsGroupLookSub => 'Tema, tamaño del texto, idioma';

  @override
  String get settingsGroupRecipesSub => 'Unidades, ingredientes, nutrición';

  @override
  String get settingsGroupPlanningSub => 'Pasillos, despensa, recordatorios';

  @override
  String get settingsGroupLabels => 'Etiquetas y categorías';

  @override
  String get settingsGroupLabelsSub => 'Cómo se ordenan las recetas';

  @override
  String get settingsGroupData => 'Copia de seguridad y datos';

  @override
  String get settingsGroupDataSub => 'Exportar, transferir, papelera';

  @override
  String get settingsAllergiesNone => 'Ninguna';

  @override
  String get convertUnitsSub => 'Cuando una receta usa el otro sistema';

  @override
  String get importUpdateTitle => 'Importar y actualizar lo existente';

  @override
  String get importUpdateSub => 'Actualiza los recetarios y recetas que coinciden y añade los nuevos';

  @override
  String get getPremium => 'Obtener Premium';

  @override
  String get premiumOnceNote => 'Un solo pago, sin suscripción';

  @override
  String get premiumPitch => 'Premium sincroniza tus recetas en todos tus dispositivos y las comparte con tu familia.';

  @override
  String get trashIntro => 'Las recetas se eliminan para siempre cuando se acaba su plazo.';

  @override
  String get allergyIntro => 'Elige lo que evitas. Las recetas que lo contienen muestran un aviso.';

  @override
  String get allergyCheckLabel => 'Los avisos leen los nombres de los ingredientes y pueden pasar algo por alto. Revisa siempre la etiqueta.';

  @override
  String get themeOthers => 'Otros temas';

  @override
  String get themeMakeOwn => 'Crea tu propio tema';

  @override
  String get themeMatchDevice => 'Como el dispositivo';

  @override
  String get moreBringIn => 'Traer recetas';

  @override
  String get moreSharingHelp => 'Compartir y ayuda';

  @override
  String get substitutionsShort => 'Sustituciones';

  @override
  String get aboutWhatsNew => 'Novedades';

  @override
  String get autoConvertTitle => 'Convertir unidades por mí';

  @override
  String get restoreAPurchase => 'Restaurar una compra';

  @override
  String get accountFollowersRow => 'Seguidores';

  @override
  String get premiumHeadline => 'Tus recetas, en todos tus dispositivos';

  @override
  String premiumPayOnce(String price) {
    return 'Paga $price una sola vez. Sin suscripción.';
  }

  @override
  String get premiumFreeStays => 'Las recetas ilimitadas siguen siendo gratis en cualquier caso.';

  @override
  String get familyHeadline => 'Una cocina, el móvil de todos';

  @override
  String get familyPitch => 'Hasta 30 personas. Todo se mantiene al día.';

  @override
  String get familyPitchCookbooks => 'Recetarios compartidos';

  @override
  String get familyPitchList => 'Una sola lista de la compra';

  @override
  String get familyPitchPlan => 'El mismo plan de comidas';

  @override
  String get familyHaveCode => 'Tengo un código';

  @override
  String get familyStart => 'Crear una familia';

  @override
  String get familyOwnerWord => 'Propietario';

  @override
  String get helpSearchHint => '¿Con qué necesitas ayuda?';

  @override
  String get helpGetInTouch => 'Contacto';

  @override
  String get helpEmailUs => 'Escríbenos';

  @override
  String get helpReportProblem => 'Informar de un problema';

  @override
  String get helpSuggest => 'Sugerir algo';

  @override
  String get helpSeeAll => 'Ver todas las preguntas';

  @override
  String get helpImportSocial => 'Importar desde Instagram o TikTok';

  @override
  String get helpMoveDevice => 'Pasar recetas a un móvil nuevo';

  @override
  String get transferMoveTitle => 'Pasar a otro dispositivo';

  @override
  String get transferOnceNote => 'Copia tus recetas, recetarios y planes de comidas una vez.';

  @override
  String get transferThisHas => 'Este dispositivo tiene mis recetas';

  @override
  String get transferThisHasSub => 'Muestra un código para el otro';

  @override
  String get transferThisNew => 'Este es el dispositivo nuevo';

  @override
  String get transferThisNewSub => 'Escribe el código o escanéalo';

  @override
  String get transferThisNewSubTyped => 'Escribe el código del otro';

  @override
  String get transferStepNote => '¿Quieres que sigan iguales? Eso es la sincronización Premium.';

  @override
  String get guidesFastest => 'La forma más rápida';

  @override
  String get guidesFastestBody => 'Abre la receta donde sea, toca Compartir y elige Recipe Spellbook.';

  @override
  String get guidesSocial => 'Redes sociales';

  @override
  String get guidesElse => 'Todo lo demás';

  @override
  String get isbnScanBack => 'Escanea la contraportada';

  @override
  String get isbnFitFrame => 'Coloca el código de barras dentro del marco';

  @override
  String get isbnTypeInstead => 'Escribir el número';

  @override
  String get flashLabel => 'Flash';

  @override
  String get nutritionExample => 'Ejemplo, por ración';

  @override
  String get nutritionChartRow => 'Gráfico';

  @override
  String get nutritionColorsRow => 'Colores';

  @override
  String get nutritionShownRow => 'Nutrientes visibles';

  @override
  String get nutritionFillTitle => 'Completar la nutrición que falta';

  @override
  String get nutritionFillSub => 'Para todas las recetas';

  @override
  String substitutionsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opciones más',
      one: '1 opción más',
    );
    return '$_temp0';
  }

  @override
  String pantryCookNeed(String items) {
    return 'Falta: $items';
  }

  @override
  String pantryCookNeedMore(String items, int count) {
    return '$items y $count más';
  }

  @override
  String get pantryCookHaveThis => 'Lo tengo';

  @override
  String get pantryCookDetails => 'Ver qué falta';

  @override
  String get plannerSetTime => 'Poner hora';

  @override
  String get settingsLightOrDark => 'Claro u oscuro';

  @override
  String get recipeTitleMissing => 'Ponle primero un título a la receta';

  @override
  String get servingsFewer => 'Menos porciones';

  @override
  String get servingsMore => 'Más porciones';

  @override
  String cookLogSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cocinada $count veces, la última el $date',
      one: 'Cocinada una vez, el $date',
    );
    return '$_temp0';
  }

  @override
  String get cookLogTitle => 'Diario de cocina';

  @override
  String get cookLogNote => 'Nota (opcional)';

  @override
  String get cookLogNoteHint => 'La próxima vez, menos sal';

  @override
  String get cookLogFinished => 'Buen provecho';

  @override
  String get cookLogFinishedBody => 'Ya está en tu diario de cocina. ¿Algo que recordar para la próxima vez?';

  @override
  String get cookLogAdded => 'Añadido a tu diario de cocina';

  @override
  String get cookLogDeleteConfirm => '¿Eliminar esta entrada del diario de cocina?';

  @override
  String cookLogDate(String date) {
    return 'Cocinada el $date';
  }

  @override
  String get morePhotosTitle => 'Más fotos';

  @override
  String morePhotosCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String photoPosition(int current, int total) {
    return 'Foto $current de $total';
  }

  @override
  String get videoLinkLabel => 'Enlace al vídeo';

  @override
  String get videoLinkInvalid => 'Esto no es un enlace web';

  @override
  String videoWatch(String site) {
    return 'Ver el vídeo en $site';
  }

  @override
  String get videoOpenFailed => 'No se pudo abrir el vídeo';

  @override
  String get cookingReturn => 'Volver a cocinar';

  @override
  String cookingSwitchTo(String recipe) {
    return 'Cambiar a $recipe';
  }

  @override
  String get exactAlarmTitle => 'Que los temporizadores suenen a tiempo';

  @override
  String get exactAlarmBody => 'Cuando el teléfono está en reposo, Android puede retrasar un temporizador varios minutos. Permite las alarmas y recordatorios para Recipe Spellbook en la siguiente pantalla para recibir el aviso a tiempo.';

  @override
  String get exactAlarmAllow => 'Abrir ajustes';

  @override
  String get cookModeVoiceHint => 'Escuchando. Di siguiente, atrás, parar o temporizador 5 minutos';

  @override
  String get communitySignInToBlock => 'Inicia sesión para bloquear a alguien';

  @override
  String get communityBlock => 'Bloquear';

  @override
  String communityBlockPerson(String name) {
    return 'Bloquear a $name';
  }

  @override
  String communityBlockTitle(String name) {
    return '¿Bloquear a $name?';
  }

  @override
  String get communityBlockBody => 'Sus recetarios y recetas desaparecen de tu Comunidad y dejáis de seguiros. Las recetas que ya guardaste siguen en tu biblioteca. Puedes desbloquear a esta persona cuando quieras desde tu cuenta.';

  @override
  String communityBlocked(String name) {
    return '$name está en tu lista de bloqueo';
  }

  @override
  String communityBlockedHereOnly(String name) {
    return '$name ya no aparece en este dispositivo. Aún no se pudo guardar en tu cuenta, así que tus otros dispositivos quizá sigan mostrando lo que comparte.';
  }

  @override
  String get communityUnblock => 'Desbloquear';

  @override
  String communityUnblocked(String name) {
    return '$name ya no está en tu lista de bloqueo';
  }

  @override
  String get communityUnblockFailed => 'No se pudo desbloquear. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String communityYouBlocked(String name) {
    return 'Bloqueaste a $name';
  }

  @override
  String get communityYouBlockedBody => 'Desbloquea a esta persona para volver a ver lo que comparte.';

  @override
  String get communityReportRecipeTitle => 'Reportar esta receta';

  @override
  String get communityReportSentTitle => 'Informe enviado';

  @override
  String communityReportSentBody(String name) {
    return 'Gracias. Lo revisaremos pronto. También puedes bloquear a $name para no ver más lo que comparte.';
  }

  @override
  String get communityReportNote => 'Nota (opcional)';

  @override
  String get communityReportNoteHint => 'Cuéntanos qué está mal para encontrarlo antes.';

  @override
  String get communityReportSend => 'Enviar informe';

  @override
  String get blockedPeople => 'Personas bloqueadas';

  @override
  String get blockedPeopleIntro => 'No ves lo que estas personas comparten en la Comunidad.';

  @override
  String get blockedPeopleEmpty => 'No has bloqueado a nadie. Puedes bloquear a alguien desde su página o desde el menú de cualquier cosa que haya compartido en la Comunidad.';

  @override
  String get blockedOnThisDevice => 'Por ahora solo en este dispositivo';

  @override
  String get adminOpenAndReview => 'Abrir y revisar';

  @override
  String get adminBan => 'Expulsar';

  @override
  String get adminWarn => 'Advertir';

  @override
  String adminBanTitle(String name) {
    return '¿Expulsar a $name?';
  }

  @override
  String get adminBanBody => 'Se cierra su sesión en todas partes y no puede volver a entrar. Lo que publicó se oculta en la Comunidad. Puedes deshacerlo en Informes de cuentas resueltos.';

  @override
  String adminWarnTitle(String name) {
    return '¿Advertir a $name?';
  }

  @override
  String get adminWarnBody => 'El informe se cierra con una advertencia registrada. Su cuenta y lo que publicó quedan como están.';

  @override
  String adminBanned(String name) {
    return 'Cuenta expulsada: $name';
  }

  @override
  String adminWarned(String name) {
    return 'Advertencia registrada para $name';
  }

  @override
  String get adminUnban => 'Levantar expulsión';

  @override
  String adminUnbanned(String name) {
    return '$name puede volver a entrar';
  }

  @override
  String get adminUnbanFailed => 'No se pudo levantar la expulsión. Es posible que el servidor aún no lo permita.';

  @override
  String get adminHandledReports => 'Informes de cuentas resueltos';

  @override
  String adminRemoveTitle(String title) {
    return '¿Quitar \"$title\"?';
  }

  @override
  String get adminRemoveBody => 'Desaparece de la Comunidad para todos. Las copias ya guardadas se conservan.';

  @override
  String adminApprovedItem(String title) {
    return '\"$title\" está publicado';
  }

  @override
  String adminRemovedItem(String title) {
    return 'Se quitó \"$title\"';
  }

  @override
  String get adminLoadPartFailed => 'Una parte no se pudo cargar. Actualiza para intentarlo de nuevo.';

  @override
  String get adminReasonNone => 'Sin motivo indicado';

  @override
  String get adminReasonBadText => 'Palabras que quizá no se permiten';

  @override
  String get adminReasonUserReport => 'Reportado por alguien';

  @override
  String get adminReasonUnscanned => 'Las fotos no se revisaron automáticamente. Míralas antes de decidir.';

  @override
  String get communityUpdateUnderReview => 'Guardado. Tu cambio está en revisión y se verá cuando se apruebe.';

  @override
  String publicationsUpdateAllUnderReview(int count, String titles) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString están en revisión: $titles',
      one: '1 está en revisión: $titles',
    );
    return '$_temp0';
  }

  @override
  String get shareLiveExplained => 'Quien se une ve tus cambios al momento. El enlace funciona hasta que lo desactives.';

  @override
  String get shareCopyExplained => 'Una copia tal como está ahora. Cualquiera con el enlace puede abrirla y guardarla durante 24 horas. No incluye cambios posteriores.';

  @override
  String get shareNotesHint => 'Desactivado: tus notas se quedan contigo. Tu valoración nunca se comparte.';

  @override
  String get shareTurnOff => 'Desactivar';

  @override
  String get shareLiveLinkOff => 'El enlace está desactivado. Quienes ya se unieron siguen.';

  @override
  String get shareCopyLinkOff => 'El enlace ya no funciona';

  @override
  String get shareTurnOffFailed => 'No se pudo desactivar el enlace y sigue funcionando. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get shareStop => 'Dejar de compartir';

  @override
  String shareStopTitle(String name) {
    return '¿Dejar de compartir \"$name\"?';
  }

  @override
  String get shareStopBody => 'El enlace de invitación deja de funcionar y los demás pierden el acceso. No se borra nada de tus dispositivos.';

  @override
  String get shareStopFailed => 'No se pudo dejar de compartir del todo. Puede que alguien aún tenga acceso. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String shareRemovePersonTitle(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String get shareRemovePersonBody => 'Pierde el acceso. El enlace de invitación también deja de funcionar, para que no pueda volver con él. Crea uno nuevo para invitar a otros.';

  @override
  String sharePersonRemoved(String name) {
    return '$name ya no tiene acceso';
  }

  @override
  String get shareRemoveFailed => 'No se pudo quitar el acceso por completo. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get sharePermissionFailed => 'No se pudo cambiar el permiso. Inténtalo de nuevo.';

  @override
  String get shareLoadFailed => 'No se pudo cargar quién tiene acceso. Revisa tu conexión.';

  @override
  String shareHoursLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Funciona $countString horas más',
      one: 'Funciona 1 hora más',
    );
    return '$_temp0';
  }

  @override
  String get myShareLinks => 'Mis enlaces compartidos';

  @override
  String get myShareLinksEmpty => 'Ahora no hay enlaces activos. Los enlaces que compartas aparecen aquí para que puedas desactivarlos.';

  @override
  String get myShareLinksLive => 'Enlaces en vivo';

  @override
  String get myShareLinksCopies => 'Enlaces temporales';

  @override
  String get familyLoadFailed => 'No se pudo cargar tu familia. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get familyActionFailed => 'No funcionó y no cambió nada. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String familyRemoveEnds(String name) {
    return '$name pierde los recetarios y las listas que comparte la familia, y la familia pierde los suyos. También deja la despensa familiar. El código de la familia cambia, así que necesitará una nueva invitación para volver.';
  }

  @override
  String get familyLeaveEnds => 'Pierdes los recetarios y las listas que la familia comparte contigo, y ellos pierden los tuyos. También dejas la despensa familiar. Tus propias recetas se quedan contigo. Para volver necesitas una invitación.';

  @override
  String get familyDeleteEnds => 'Se quita a todos. Los recetarios y las listas que comparten entre ustedes y la despensa familiar dejan de compartirse, y el código de la familia deja de funcionar. Cada persona conserva sus propias recetas. No se puede deshacer.';

  @override
  String get premiumGet => 'Obtener Premium';

  @override
  String get priceBeforePay => 'Verás el precio antes de pagar.';

  @override
  String get priceLoadAgain => 'Volver a cargar el precio';

  @override
  String get purchaseNotAllowed => 'Las compras están desactivadas en este dispositivo o en esta cuenta de la tienda. Revisa los ajustes de la tienda.';

  @override
  String get purchaseUnavailable => 'La tienda no puede vender Premium ahora. Inténtalo más tarde.';

  @override
  String get purchaseOtherAccount => 'Esta compra pertenece a otra cuenta de Recipe Spellbook. Inicia sesión con ella para usarla.';

  @override
  String get purchaseBusy => 'Hay otra compra en curso. Espera un momento.';

  @override
  String get purchaseDidNotGoThrough => 'La compra no se completó. Inténtalo de nuevo en un momento.';

  @override
  String get filterWithIngredients => 'Con estos ingredientes';

  @override
  String get filterWithoutIngredients => 'Sin estos ingredientes';

  @override
  String get filterAddIngredient => 'Añadir un ingrediente';

  @override
  String get filterMaxTime => 'Listo en un máximo de';

  @override
  String get filterMinRating => 'Valoración mínima';

  @override
  String filterStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estrellas o más',
      one: '1 estrella o más',
    );
    return '$_temp0';
  }

  @override
  String get filterFavoritesOnly => 'Solo favoritos';

  @override
  String get filterAllergyFree => 'Sin mis alergias';

  @override
  String get filterSaved => 'Filtros guardados';

  @override
  String get filterSave => 'Guardar este filtro';

  @override
  String get filterName => 'Nombre del filtro';

  @override
  String filterDeleted(String name) {
    return '«$name» eliminado';
  }

  @override
  String get plannerCopyDay => 'Copiar este día';

  @override
  String get plannerCopyWeek => 'Copiar esta semana';

  @override
  String get plannerCopyTo => 'Copiar a';

  @override
  String get plannerCopyWeekTo => 'Elige un día de la semana de destino';

  @override
  String plannerMealsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comidas añadidas',
      one: '1 comida añadida',
    );
    return '$_temp0';
  }

  @override
  String get plannerMealsAlreadyThere => 'Estas comidas ya están planificadas ahí';

  @override
  String get plannerSaveMenu => 'Guardar esta semana como menú';

  @override
  String get plannerMenus => 'Mis menús';

  @override
  String get plannerMenusEmpty => 'Aún no hay menús. Guarda una semana que te guste y vuelve a planificarla cuando quieras.';

  @override
  String get plannerMenuName => 'Nombre del menú';

  @override
  String plannerMenuSaved(String name) {
    return '«$name» guardado en tus menús';
  }

  @override
  String plannerMenuDeleted(String name) {
    return '«$name» eliminado';
  }

  @override
  String get plannerMenuStart => 'Primer día del menú';

  @override
  String plannerMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comidas',
      one: '1 comida',
      zero: 'Sin comidas',
    );
    return '$_temp0';
  }

  @override
  String get plannerRepeatWeekly => 'Repetir cada semana';

  @override
  String get plannerRepeatHowLong => '¿Durante cuántas semanas más?';

  @override
  String plannerWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas',
      one: '1 semana',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutrition => 'Nutrición';

  @override
  String get plannerNutritionPerPerson => 'Para una persona';

  @override
  String plannerNutritionMissing(int missing, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing de $total comidas no tienen datos nutricionales y no se cuentan',
      one: '1 de $total comidas no tiene datos nutricionales y no se cuenta',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutritionNone => 'Ninguna de las recetas planificadas tiene datos nutricionales todavía. Puedes añadirlos en la página de la receta.';

  @override
  String get plannerNutritionWeekTotal => 'Toda la semana';

  @override
  String get plannerSendToCalendar => 'Enviar al calendario';

  @override
  String get plannerSendToCalendarHint => 'Crea un archivo de calendario (.ics) que cualquier app de calendario puede abrir. Si lo envías de nuevo, se actualizan los mismos eventos.';

  @override
  String get plannerThisDay => 'Este día';

  @override
  String get plannerChooseDates => 'Elegir fechas';

  @override
  String get plannerCalendarSaved => 'Archivo de calendario guardado';

  @override
  String get plannerNoMealsInDates => 'No hay comidas planificadas en estas fechas';

  @override
  String get sharedChooseCookbookMessage => 'Elige el recetario para lo que has compartido.';

  @override
  String get clipPastePrompt => 'Esta receta es larga, así que tu navegador la ha copiado. Toca Pegar receta para traerla.';

  @override
  String get clipPasteAction => 'Pegar receta';

  @override
  String get clipReadPageInstead => 'Leer la página en su lugar';

  @override
  String get clipPasteOther => 'El portapapeles contiene ahora otra cosa. Vuelve a guardar la receta desde tu navegador o lee la página.';

  @override
  String get translateSentToGoogle => 'El texto de la receta se envía a Google para traducirlo.';

  @override
  String get translateIncludeNotes => 'Incluir mis notas';

  @override
  String get savedTranslationNote => 'Este texto es una traducción guardada.';

  @override
  String get backToOriginal => 'Volver al original';

  @override
  String get backToOriginalMessage => 'La receta recupera el texto que tenía antes de la traducción. Se pierden los cambios hechos en el texto desde entonces.';

  @override
  String get backToOriginalDone => 'Se ha recuperado el texto original';

  @override
  String get bringRecipesTitle => 'Traer mis recetas de otra app';

  @override
  String get bringRecipesQuestion => '¿Dónde están tus recetas ahora?';

  @override
  String get bringRecipesHaveFile => 'Ya tengo el archivo';

  @override
  String get bringRecipesOtherDevice => 'Recipe Spellbook en otro dispositivo';

  @override
  String get bringRecipesChooseFile => 'Elegir el archivo';

  @override
  String get guideCopyLinkTitle => 'Copia el enlace';

  @override
  String get guideCopyLinkDesc => 'Abre la receta en tu navegador y copia la dirección de la página.';

  @override
  String get guidePasteLinkTitle => 'Pégalo aquí';

  @override
  String get guidePasteLinkDesc => 'En Recipe Spellbook, haz clic en + y luego en Pegar.';

  @override
  String get guidesFastestBodyDesktop => 'Copia la dirección de la página de la receta, haz clic en + y luego en Pegar.';

  @override
  String get allergyNothingFound => 'No se encontró ninguno de tus alérgenos. Revisa siempre las etiquetas.';

  @override
  String get allergyNotChecked => 'No se pudieron comprobar las alergias en esta receta. Lee tú mismo los ingredientes y las etiquetas.';

  @override
  String get allergyPartlyChecked => 'Algunos ingredientes no se pudieron comprobar.';

  @override
  String barcodeAllergyContains(String allergens) {
    return 'Contiene $allergens';
  }

  @override
  String barcodeAllergyTraces(String allergens) {
    return 'Puede contener trazas de $allergens';
  }

  @override
  String get barcodeAllergyNone => 'No figura ninguno de tus alérgenos. Revisa la etiqueta para estar seguro.';

  @override
  String get barcodeAllergyUnknown => 'No hay información sobre alérgenos de este producto. Revisa la etiqueta.';

  @override
  String get shoppingFavoriteAdd => 'Añadir a favoritos';

  @override
  String get shoppingFavoriteRemove => 'Quitar de favoritos';

  @override
  String get shoppingFavoritesEmpty => 'Marca un artículo de tu lista con una estrella y lo tendrás aquí para añadirlo con un toque.';

  @override
  String get shoppingRepeat => 'Repetir';

  @override
  String get shoppingRepeatNever => 'Nunca';

  @override
  String shoppingRepeatEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String shoppingRepeatAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artículos repetidos añadidos',
      one: '1 artículo repetido añadido',
    );
    return '$_temp0';
  }

  @override
  String get shoppingItemNote => 'Nota';

  @override
  String get sessionEndedMessage => 'Vuelve a iniciar sesión para seguir sincronizando.';

  @override
  String get signOutEverywhere => 'Cerrar sesión en todas partes';

  @override
  String get signOutEverywhereBody => 'Se cerrará la sesión en los demás teléfonos, tabletas y ordenadores que usan tu cuenta. Este dispositivo seguirá conectado.';

  @override
  String get signOutEverywhereDone => 'Se ha cerrado la sesión en tus demás dispositivos.';

  @override
  String get signOutEverywhereFailed => 'No ha funcionado. Comprueba tu conexión y vuelve a intentarlo.';

  @override
  String get accountSwitchTitle => '¿De quién son estas recetas?';

  @override
  String accountSwitchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay $count recetas de otra cuenta en este dispositivo.',
      one: 'Hay 1 receta de otra cuenta en este dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String get accountSwitchAdd => 'Añadir estas recetas a esta cuenta';

  @override
  String get accountSwitchAddDetail => 'Pasan a formar parte de tus recetas y se sincronizan con tus otros dispositivos.';

  @override
  String get accountSwitchSeparate => 'Mantenerlas separadas';

  @override
  String get accountSwitchSeparateDetail => 'Tendrás aquí tu propia colección. No se borra nada: las otras recetas vuelven cuando su cuenta inicie sesión de nuevo.';

  @override
  String get syncStatusTitle => 'Estado de la sincronización';

  @override
  String get syncStatusDetail => 'Mira qué está guardado en la nube y qué no';

  @override
  String get syncStatusLast => 'Última sincronización';

  @override
  String get syncStatusNever => 'Todavía no';

  @override
  String get syncStatusAllGood => 'Todo está guardado en la nube.';

  @override
  String get syncStatusOff => 'Cloud Sync está desactivado. Tus recetas solo están en este dispositivo.';

  @override
  String syncStatusPhotosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos aún no están en la nube',
      one: '1 foto aún no está en la nube',
    );
    return '$_temp0';
  }

  @override
  String get syncRefusedTitle => 'No se pudo sincronizar';

  @override
  String get syncRefusedIntro => 'Por ahora solo están en este dispositivo. Lo demás se sigue sincronizando.';

  @override
  String syncRefusedTooLong(String field) {
    return 'Demasiado largo: $field. Acórtalo y se sincronizará.';
  }

  @override
  String syncRefusedField(String field) {
    return 'Algo no está bien aquí: $field. Revísalo y guarda la receta de nuevo.';
  }

  @override
  String get syncRefusedTooLarge => 'Esta receta es demasiado grande para sincronizarla. Acórtala o divídela en dos.';

  @override
  String get syncRefusedOther => 'El servidor no aceptó esta receta. Ábrela, revísala y guárdala de nuevo.';

  @override
  String syncRefusedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se aceptaron $count elementos más, como artículos de la compra o comidas planificadas',
      one: 'No se aceptó 1 elemento más, como un artículo de la compra o una comida planificada',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupTitle => 'Copias de seguridad automáticas';

  @override
  String get autoBackupDetail => 'Una copia completa de tus recetas y fotos, guardada sin que hagas nada';

  @override
  String get autoBackupHowOften => 'Con qué frecuencia';

  @override
  String get autoBackupDaily => 'Cada día';

  @override
  String get autoBackupWeekly => 'Cada semana';

  @override
  String get autoBackupKeep => 'Copias que se conservan';

  @override
  String get autoBackupFolder => 'Carpeta';

  @override
  String get autoBackupInApp => 'Dentro de la app';

  @override
  String get autoBackupInAppHint => 'Las copias dentro de la app se pierden al desinstalarla. De vez en cuando, comparte una para guardarla en otro sitio.';

  @override
  String get autoBackupChooseFolder => 'Elegir una carpeta';

  @override
  String get autoBackupUseApp => 'Guardarlas dentro de la app';

  @override
  String get autoBackupLast => 'Última copia';

  @override
  String get autoBackupNow => 'Hacer copia ahora';

  @override
  String get autoBackupRunning => 'Haciendo la copia...';

  @override
  String get autoBackupDone => 'Copia guardada.';

  @override
  String get autoBackupFailed => 'No se pudo guardar la copia. Las copias anteriores siguen ahí.';

  @override
  String get autoBackupNoSpace => 'No hay espacio suficiente para una copia. Libera espacio e inténtalo de nuevo.';

  @override
  String get autoBackupNoFolder => 'La app no puede guardar en esta carpeta. Elige otra.';

  @override
  String get autoBackupList => 'Copias guardadas';

  @override
  String get autoBackupRestoreTitle => '¿Restaurar esta copia?';

  @override
  String get autoBackupRestoreBody => 'Se añaden las recetas que faltan aquí. Las que son más recientes aquí se quedan como están. No se borra nada.';

  @override
  String get safetyCopiesTitle => 'Copias de seguridad previas';

  @override
  String get safetyCopiesDetail => 'Vuelve a como estaba todo antes de una actualización, una restauración o un borrado';

  @override
  String get safetyCopiesEmpty => 'Aún no hay copias. La app crea una por sí sola antes de una actualización, una restauración o un borrado, y conserva las tres últimas.';

  @override
  String get safetyCopyUpgrade => 'Antes de una actualización';

  @override
  String get safetyCopyRestore => 'Antes de una restauración';

  @override
  String get safetyCopyReset => 'Antes de borrar los datos locales';

  @override
  String get safetyCopyGoBack => 'Antes de volver a una copia';

  @override
  String get safetyCopyUse => 'Volver';

  @override
  String get safetyCopyUseTitle => '¿Volver a esta copia?';

  @override
  String safetyCopyUseBody(String date) {
    return 'Tus recetas vuelven a como estaban el $date. También se guarda una copia de como están ahora, así que puedes deshacerlo.';
  }

  @override
  String get safetyCopyUsed => 'Listo. Tus recetas han vuelto.';

  @override
  String get safetyCopyFailed => 'No se pudo usar esta copia. No se ha cambiado nada.';

  @override
  String get trashRecipesHeading => 'Recetas';

  @override
  String trashCookbookDelete(String name) {
    return '¿Eliminar para siempre \"$name\" y todas sus recetas? No se puede deshacer.';
  }

  @override
  String get resetSaving => 'Guardando antes todo en la nube...';

  @override
  String get resetNotSaved => 'No se pudo guardar todo en la nube. Lo que solo está en este dispositivo se perdería.';

  @override
  String restorePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron restaurar $count fotos.',
      one: 'No se pudo restaurar 1 foto.',
    );
    return '$_temp0';
  }

  @override
  String get restoreDiskFull => 'No hay espacio suficiente en este dispositivo, así que no se importó nada. Libera espacio e inténtalo de nuevo.';

  @override
  String get restoreAlreadyHere => 'Todo lo de esta copia de seguridad ya está aquí.';

  @override
  String get errorTryAgainHint => 'Inténtalo de nuevo.';

  @override
  String get errorDeviceFull => 'No hay suficiente espacio en este dispositivo. Libera espacio e inténtalo de nuevo.';

  @override
  String get communityPublishTooLarge => 'Este recetario tiene demasiadas fotos para publicarlo. Quita algunas e inténtalo de nuevo.';

  @override
  String importRecipesUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count recetas de este archivo y no están en la lista.',
      one: 'No se pudo leer 1 receta de este archivo y no está en la lista.',
    );
    return '$_temp0';
  }

  @override
  String get aiUntickHint => 'Desmarca las que no quieras importar.';

  @override
  String aiKeepCount(int count, int total) {
    return 'Se importarán $count de $total.';
  }

  @override
  String get aiNothingSelected => 'Nada seleccionado';

  @override
  String get aiHidePrompt => 'Ocultar instrucción';

  @override
  String get aiViewPrompt => 'Ver instrucción';

  @override
  String aiIncludeRecipe(String title) {
    return 'Importar $title';
  }

  @override
  String aiLeaveOutRecipe(String title) {
    return 'Omitir $title';
  }

  @override
  String unitsDefaultIs(String system) {
    return 'Predeterminado: $system';
  }

  @override
  String get unitsDefaultOriginal => 'Predeterminado: siempre como está escrito';

  @override
  String get unitsChangeDefault => 'Cambiar el valor predeterminado en Ajustes';

  @override
  String exampleValue(String example) {
    return 'p. ej., $example';
  }

  @override
  String recipesMovedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas movidas a \"$name\"',
      one: 'Receta movida a \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String recipesCopiedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas copiadas a \"$name\"',
      one: 'Receta copiada a \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String get quickAccessSortPriority => 'Prioridad';

  @override
  String get listGenPickAll => 'Elige una receta para cada ingrediente';

  @override
  String listGenTooManyRecipes(int count) {
    return 'Solo se usan las primeras $count recetas. Pueden faltar algunas recetas vinculadas.';
  }

  @override
  String get listGenLinksTooDeep => 'Estas recetas están vinculadas en muchos niveles. Pueden faltar algunas.';

  @override
  String get storeListTitle => 'Lista de la compra de Recipe Spellbook';

  @override
  String storeCreatingList(String store) {
    return 'Creando la lista en $store...';
  }

  @override
  String nutriWarnFiber(int grams) {
    return 'La fibra ($grams g) parece muy alta. La mayoría de las recetas tiene de 5 a 30 g en total.';
  }

  @override
  String nutriWarnSugar(int sugar, int carbs) {
    return 'El azúcar ($sugar g) supera el total de carbohidratos ($carbs g). Revisa los ingredientes asignados.';
  }

  @override
  String nutriWarnProtein(int grams) {
    return 'Las proteínas ($grams g) son inusualmente altas. Revisa los ingredientes asignados.';
  }

  @override
  String nutriWarnCalories(int calories) {
    return 'Las calorías no encajan con las proteínas, los carbohidratos y las grasas. Se esperaban unas $calories kcal.';
  }

  @override
  String nutriWarnFat(int grams) {
    return 'La grasa ($grams g) parece alta. Revisa las cantidades de mantequilla y aceite.';
  }

  @override
  String importedFromSource(String source) {
    return 'Importado de $source';
  }

  @override
  String get importedFromWeb => 'Importado de la web';

  @override
  String get platformWeb => 'la web';

  @override
  String get backupCollecting => 'Reuniendo datos...';

  @override
  String backupDownloadingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Descargando $count fotos...',
      one: 'Descargando $count foto...',
    );
    return '$_temp0';
  }

  @override
  String get backupWriting => 'Escribiendo datos...';

  @override
  String get backupCompressing => 'Comprimiendo...';

  @override
  String backupWritingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardando la copia con $count fotos...',
      one: 'Guardando la copia con $count foto...',
    );
    return '$_temp0';
  }

  @override
  String get exportSaveRecipes => 'Guardar recetas';

  @override
  String get exportSaveBackup => 'Guardar copia completa';

  @override
  String get exportSubject => 'Exportación de Recipe Spellbook';

  @override
  String get backupSubject => 'Copia completa de Recipe Spellbook';

  @override
  String get importedCookbookName => 'Recetario importado';

  @override
  String nameImported(String name) {
    return '$name (importado)';
  }

  @override
  String nameCopy(String name) {
    return '$name (copia)';
  }

  @override
  String get communityAnonymousChef => 'Chef anónimo';

  @override
  String get untitled => 'Sin título';

  @override
  String recipeRestingNote(String time) {
    return 'Reposo o refrigeración: $time';
  }

  @override
  String get shareSomeone => 'Alguien';

  @override
  String get cookbookMember => 'Miembro';

  @override
  String guidePictureLabel(String title) {
    return 'Captura de pantalla: $title';
  }
}
