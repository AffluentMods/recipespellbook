/// What a cook can say in cooking mode, in the twelve languages of the app.
library;

import 'step_durations.dart';
import 'text_normalize.dart' show foldAccents;

enum VoiceAction { next, previous, stopTimer, startTimer }

/// [seconds] is the length of the timer to start.
typedef VoiceCommand = ({VoiceAction action, int? seconds});

class _Words {
  const _Words({
    required this.next,
    required this.previous,
    required this.stop,
    required this.timer,
    this.weakStop = const [],
    this.said = const {},
  });

  final List<String> next;
  final List<String> previous;
  final List<String> stop;
  final List<String> timer;

  /// Words that only mean stop when no time was said: the Spanish "para" is
  /// also "for".
  final List<String> weakStop;

  /// Times a recogniser writes out in words, and the figures they are read as.
  final Map<String, String> said;
}

const _english = _Words(
  next: ['next', 'forward', 'continue'],
  previous: ['back', 'previous'],
  stop: ['stop', 'pause', 'cancel'],
  timer: ['timer', 'timers'],
  said: {
    'half an hour': '30 minutes', 'half hour': '30 minutes', 'quarter of an hour': '15 minutes',
    'an hour and a half': '90 minutes', 'one hour and a half': '90 minutes',
    '1 hour and a half': '90 minutes', 'one and a half hours': '90 minutes',
    '1 and a half hours': '90 minutes', 'hours and a half': 'hours 30 minutes',
    'half a minute': '30 seconds', 'an': '1', 'a': '1', 'one': '1',
    'two': '2', 'three': '3', 'four': '4', 'five': '5', 'six': '6', 'seven': '7', 'eight': '8',
    'nine': '9', 'ten': '10', 'fifteen': '15', 'twenty': '20', 'thirty': '30', 'forty': '40',
    'forty five': '45', 'forty-five': '45',
  },
);

const _languages = <String, _Words>{
  'en': _english,
  'de': _Words(
    next: ['weiter', 'nächste', 'nächster', 'nächsten', 'nächstes', 'vorwärts'],
    previous: ['zurück', 'vorherige', 'vorheriger', 'vorherigen'],
    stop: ['stopp', 'stoppen', 'stop', 'pause', 'abbrechen', 'anhalten', 'beenden'],
    timer: ['timer', 'wecker', 'kurzzeitwecker', 'eieruhr'],
    said: {
      'eine halbe stunde': '30 Minuten', 'halbe stunde': '30 Minuten',
      'dreiviertelstunde': '45 Minuten', 'eine viertelstunde': '15 Minuten',
      'viertelstunde': '15 Minuten', 'eineinhalb stunden': '90 Minuten',
      'anderthalb stunden': '90 Minuten', 'einer': '1', 'einen': '1', 'eine': '1', 'ein': '1',
      'zwei': '2', 'drei': '3', 'vier': '4', 'fünf': '5', 'sechs': '6', 'sieben': '7',
      'acht': '8', 'neun': '9', 'zehn': '10', 'fünfzehn': '15', 'zwanzig': '20',
      'dreißig': '30', 'vierzig': '40', 'fünfundvierzig': '45',
    },
  ),
  'es': _Words(
    next: ['siguiente', 'adelante', 'continuar', 'continúa', 'próximo', 'avanza'],
    previous: ['atrás', 'anterior', 'volver', 'vuelve'],
    stop: ['parar', 'detener', 'detén', 'cancelar', 'cancela', 'pausa', 'stop'],
    weakStop: ['para'],
    timer: ['temporizador', 'timer', 'cronómetro', 'alarma'],
    said: {
      'hora y media': 'hora 30 minutos', 'horas y media': 'horas 30 minutos',
      'media hora': '30 minutos', 'un cuarto de hora': '15 minutos',
      'cuarto de hora': '15 minutos', 'una': '1', 'un': '1', 'uno': '1',
      'dos': '2', 'tres': '3', 'cuatro': '4', 'cinco': '5', 'seis': '6', 'siete': '7',
      'ocho': '8', 'nueve': '9', 'diez': '10', 'quince': '15', 'veinte': '20',
      'treinta': '30', 'cuarenta': '40', 'cuarenta y cinco': '45',
    },
  ),
  'fr': _Words(
    next: ['suivant', 'suivante', 'continue', 'continuer', 'avance'],
    previous: ['retour', 'précédent', 'précédente', 'arrière'],
    stop: ['arrête', 'arrêter', 'arrêtez', 'stop', 'pause', 'annule', 'annuler'],
    timer: ['minuteur', 'minuterie', 'timer', 'chronomètre'],
    said: {
      'heure et demie': 'heure 30 minutes', 'heures et demie': 'heures 30 minutes',
      'une demi-heure': '30 minutes', 'une demi heure': '30 minutes',
      'demi-heure': '30 minutes', 'demi heure': '30 minutes',
      "un quart d'heure": '15 minutes', "quart d'heure": '15 minutes', 'une': '1', 'un': '1',
      'deux': '2', 'trois': '3', 'quatre': '4', 'cinq': '5', 'six': '6', 'sept': '7',
      'huit': '8', 'neuf': '9', 'dix': '10', 'quinze': '15', 'vingt': '20', 'trente': '30',
      'quarante': '40', 'quarante-cinq': '45', 'quarante cinq': '45',
    },
  ),
  'it': _Words(
    next: ['avanti', 'prossimo', 'prossima', 'successivo', 'successiva', 'continua'],
    previous: ['indietro', 'precedente', 'torna'],
    stop: ['ferma', 'fermare', 'stop', 'pausa', 'annulla', 'interrompi'],
    timer: ['timer', 'temporizzatore', 'cronometro'],
    said: {
      'ora e mezza': 'ora 30 minuti', 'ore e mezza': 'ore 30 minuti', "mezz'ora": '30 minuti',
      'mezzora': '30 minuti', 'mezza ora': '30 minuti', "un quarto d'ora": '15 minuti',
      "un'ora": '1 ora', 'una': '1', 'un': '1', 'uno': '1',
      'due': '2', 'tre': '3', 'quattro': '4', 'cinque': '5', 'sei': '6', 'sette': '7',
      'otto': '8', 'nove': '9', 'dieci': '10', 'quindici': '15', 'venti': '20',
      'trenta': '30', 'quaranta': '40', 'quarantacinque': '45',
    },
  ),
  'nl': _Words(
    next: ['volgende', 'verder', 'vooruit'],
    previous: ['terug', 'vorige'],
    stop: ['stop', 'stoppen', 'pauze', 'pauzeer', 'annuleer', 'annuleren'],
    timer: ['timer', 'kookwekker', 'wekker'],
    said: {
      'een half uur': '30 minuten', 'half uur': '30 minuten', 'halfuur': '30 minuten',
      'anderhalf uur': '90 minuten', 'een kwartier': '15 minuten', 'kwartier': '15 minuten',
      'een': '1', 'één': '1', 'twee': '2', 'drie': '3', 'vier': '4', 'vijf': '5', 'zes': '6',
      'zeven': '7', 'acht': '8', 'negen': '9', 'tien': '10', 'vijftien': '15',
      'twintig': '20', 'dertig': '30', 'veertig': '40', 'vijfenveertig': '45',
    },
  ),
  'pl': _Words(
    next: ['dalej', 'następny', 'następna', 'następne', 'kolejny', 'kontynuuj'],
    previous: ['wstecz', 'wróć', 'poprzedni', 'poprzednia', 'cofnij'],
    stop: ['stop', 'zatrzymaj', 'pauza', 'wstrzymaj', 'anuluj'],
    timer: ['minutnik', 'timer', 'czasomierz', 'stoper'],
    said: {
      'pół godziny': '30 minut', 'półtorej godziny': '90 minut', 'kwadrans': '15 minut',
      'na godzinę': '1 godzina', 'na minutę': '1 minuta', 'jedną': '1', 'jedna': '1',
      'jeden': '1', 'dwie': '2', 'dwa': '2', 'trzy': '3', 'cztery': '4', 'pięć': '5',
      'sześć': '6', 'siedem': '7', 'osiem': '8', 'dziewięć': '9', 'dziesięć': '10',
      'piętnaście': '15', 'dwadzieścia': '20', 'trzydzieści': '30', 'czterdzieści': '40',
      'czterdzieści pięć': '45',
    },
  ),
  'pt': _Words(
    next: ['próximo', 'próxima', 'seguinte', 'avançar', 'avança', 'continuar', 'continua'],
    previous: ['voltar', 'volta', 'volte', 'anterior', 'atrás'],
    stop: ['parar', 'pare', 'pausa', 'pausar', 'cancelar', 'cancela', 'cancele'],
    weakStop: ['para'],
    timer: ['temporizador', 'timer', 'cronômetro', 'cronómetro', 'alarme'],
    said: {
      'hora e meia': 'hora 30 minutos', 'horas e meia': 'horas 30 minutos',
      'meia hora': '30 minutos', 'um quarto de hora': '15 minutos', 'uma': '1', 'um': '1',
      'duas': '2', 'dois': '2', 'três': '3', 'quatro': '4', 'cinco': '5', 'seis': '6',
      'sete': '7', 'oito': '8', 'nove': '9', 'dez': '10', 'quinze': '15', 'vinte': '20',
      'trinta': '30', 'quarenta': '40', 'quarenta e cinco': '45',
    },
  ),
  'ru': _Words(
    next: ['дальше', 'далее', 'следующий', 'следующая', 'вперёд', 'продолжить', 'продолжай'],
    previous: ['назад', 'предыдущий', 'предыдущая', 'вернись', 'вернуться'],
    stop: ['стоп', 'останови', 'остановить', 'пауза', 'отмена', 'отмени', 'отменить'],
    timer: ['таймер', 'таймера', 'будильник'],
    said: {
      'полчаса': '30 минут', 'полтора часа': '90 минут', 'четверть часа': '15 минут',
      'на час': '1 час', 'на минуту': '1 минута', 'одну': '1', 'один': '1', 'две': '2',
      'два': '2', 'три': '3', 'четыре': '4', 'пять': '5', 'шесть': '6', 'семь': '7',
      'восемь': '8', 'девять': '9', 'десять': '10', 'пятнадцать': '15', 'двадцать': '20',
      'тридцать': '30', 'сорок': '40', 'сорок пять': '45',
    },
  ),
  'ja': _Words(
    next: ['次', '進む', '進んで', '続け'],
    previous: ['戻る', '戻って', '戻れ', '前の', '前へ'],
    stop: ['停止', '止めて', '止める', 'とめて', 'ストップ', 'キャンセル'],
    timer: ['タイマー'],
    said: {'時間半': '時間30分', '半時間': '30分'},
  ),
  'ko': _Words(
    next: ['다음', '계속', '앞으로'],
    previous: ['이전', '뒤로', '돌아가'],
    stop: ['정지', '멈춰', '중지', '취소', '그만', '스톱'],
    timer: ['타이머'],
    said: {
      '반 시간': '30분', '시간 반': '시간 30분', '열두': '12', '열한': '11', '한': '1',
      '두': '2', '세': '3', '네': '4', '다섯': '5', '여섯': '6', '일곱': '7', '여덟': '8',
      '아홉': '9', '열': '10',
    },
  ),
  'zh': _Words(
    next: ['下一', '继续', '繼續', '前进', '前進'],
    previous: ['上一', '返回', '后退', '後退', '回去'],
    stop: ['停止', '停下', '暂停', '暫停', '取消', '停'],
    timer: ['计时', '計時', '定时', '定時'],
    said: {
      '个半小时': '小时30分钟', '個半小時': '小時30分鐘', '半个小时': '30分钟',
      '半個小時': '30分鐘', '半小时': '30分钟', '半小時': '30分鐘', '一刻钟': '15分钟',
      '两': '2', '兩': '2',
    },
  ),
};

/// Written without spaces between words, or with endings on them.
const _cjk = {'ja', 'ko', 'zh'};

/// Numbers written with characters, up to 99, in front of a unit of time.
const _digits = {
  '一': 1, '二': 2, '三': 3, '四': 4, '五': 5, '六': 6, '七': 7, '八': 8, '九': 9,
  '일': 1, '이': 2, '삼': 3, '사': 4, '오': 5, '육': 6, '칠': 7, '팔': 8, '구': 9,
};
const _digit = '[一二三四五六七八九일이삼사오육칠팔구]';
const _cjkUnit = r'\s*(?:分|秒|時間|小时|小時|个小时|個小時|个钟|個鐘|시간|분|초)';
final _characterNumber = RegExp('(?:($_digit?)[十십]($_digit?)|($_digit))(?=$_cjkUnit)');

String _charactersToFigures(String text) =>
    text.replaceAllMapped(_characterNumber, (m) {
      if (m[3] != null) return '${_digits[m[3]]}';
      return '${(_digits[m[1]] ?? 1) * 10 + (_digits[m[2]] ?? 0)}';
    });

/// Lower case, accents folded, punctuation gone, one space between words and
/// one at each end, so a word can be found whole.
String _spaced(String text) {
  final folded = foldAccents(text).replaceAll('ё', 'е');
  return ' ${folded.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim()} ';
}

/// [text] with the numbers and times of [words] written as figures.
String _figures(String text, _Words words, {required bool cjk, required bool articles}) {
  final said = words.said.entries.where((e) => articles || e.value != '1').toList()
    ..sort((a, b) => b.key.length.compareTo(a.key.length));
  for (final e in said) {
    final number = int.tryParse(e.value) != null;
    text = text.replaceAll(
      cjk
          // Only in front of a unit: a Korean "두부" is tofu, not two.
          ? RegExp('${RegExp.escape(e.key)}${number ? '(?=$_cjkUnit)' : ''}')
          : RegExp('(?<![\\p{L}\\p{N}])${RegExp.escape(e.key)}(?![\\p{L}\\p{N}])',
              unicode: true, caseSensitive: false),
      e.value,
    );
  }
  return cjk ? _charactersToFigures(text) : text;
}

/// The time [heard] names, in seconds, or null.
int? _seconds(String heard, _Words words, {required bool cjk}) {
  final spans = stepDurationSpans(_figures(heard, words, cjk: cjk, articles: true));
  if (spans.isNotEmpty) return spans.first.seconds;
  // "Timer 10" is minutes. The "a" of "set a timer" is no number here.
  final bare = RegExp(r'\d+').allMatches(_figures(heard, words, cjk: cjk, articles: false)).lastOrNull;
  final n = bare == null ? 0 : int.tryParse(bare[0]!) ?? 0;
  return n > 0 && n <= 600 ? n * 60 : null;
}

VoiceCommand? _read(String heard, _Words words, {required bool cjk}) {
  final spaced = _spaced(heard);
  bool any(List<String> list) =>
      list.any((w) => cjk ? heard.contains(w) : spaced.contains(_spaced(w)));
  final stop = any(words.stop);
  if (any(words.timer) && !stop) {
    final seconds = _seconds(heard, words, cjk: cjk);
    if (seconds != null) return (action: VoiceAction.startTimer, seconds: seconds);
  }
  if (stop || any(words.weakStop)) return (action: VoiceAction.stopTimer, seconds: null);
  if (any(words.next)) return (action: VoiceAction.next, seconds: null);
  if (any(words.previous)) return (action: VoiceAction.previous, seconds: null);
  return null;
}

/// The command in [heard], said in [language] (a language code of the app)
/// or in English; null when there is none.
VoiceCommand? voiceCommandIn(String heard, String language) {
  final text = heard.replaceAll('\u2019', "'").trim();
  if (text.isEmpty) return null;
  final own = _languages[language];
  final command = own == null ? null : _read(text, own, cjk: _cjk.contains(language));
  return command ?? _read(text, _english, cjk: false);
}

/// Regions to listen in when the phone itself is set to another language.
const _regions = {
  'en': 'us', 'de': 'de', 'es': 'es', 'fr': 'fr', 'it': 'it', 'ja': 'jp',
  'ko': 'kr', 'nl': 'nl', 'pl': 'pl', 'pt': 'br', 'ru': 'ru', 'zh': 'cn',
};

/// Which of the recogniser's [available] locales ("de_DE", "de-DE") to listen
/// in for [language]: the phone's own ([system]) when it is that language,
/// else the usual region, else any. Null when the recogniser does not know
/// the language; it then listens in the phone's.
String? speechLocaleFor(String language, Iterable<String> available, {String? system}) {
  List<String> parts(String id) => id.replaceAll('_', '-').toLowerCase().split('-');
  bool speaks(String id) {
    final code = parts(id).first;
    return code == language || (language == 'zh' && code == 'cmn');
  }

  if (system != null && speaks(system)) return system;
  final fitting = available.where(speaks).toList();
  if (fitting.isEmpty) return null;
  return fitting.firstWhere((id) => parts(id).last == _regions[language],
      orElse: () => fitting.first);
}
