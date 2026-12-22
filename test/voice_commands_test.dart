// What a cook says in cooking mode, in every language of the app. "Set timer
// for 1 hour" used to start one minute, and only English was understood.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/utils/voice_commands.dart';

void main() {
  int? timer(String heard, [String language = 'en']) {
    final c = voiceCommandIn(heard, language);
    return c?.action == VoiceAction.startTimer ? c!.seconds : null;
  }

  test('hours, minutes and both', () {
    expect(timer('set timer for 1 hour'), 3600);
    expect(timer('set a timer for 1 hour 30 minutes'), 5400);
    expect(timer('set a timer for 1 hour and 30 minutes'), 5400);
    expect(timer('timer 90 seconds'), 90);
    expect(timer('Set timer for the next ten minutes'), 600);
    expect(timer('timer 10'), 600);
    expect(timer('set a timer 10'), 600);
    expect(timer('set a timer'), isNull);
    expect(timer('set a timer for an hour'), 3600);
    expect(timer('set a timer for an hour and a half'), 5400);
    expect(timer('set a timer for half an hour'), 1800);
    expect(timer('timer forty five minutes'), 2700);
  });

  const hourAndHalf = {
    'de': ['Timer 1 Stunde 30 Minuten', 'Timer für eineinhalb Stunden'],
    'es': ['temporizador para 1 hora 30 minutos', 'temporizador de una hora y media'],
    'fr': ['minuteur 1 heure 30 minutes', 'minuteur une heure et demie'],
    'it': ['timer 1 ora 30 minuti', "timer di un'ora e mezza"],
    'nl': ['timer 1 uur 30 minuten', 'timer anderhalf uur'],
    'pl': ['minutnik 1 godzina 30 minut', 'minutnik na półtorej godziny'],
    'pt': ['temporizador para 1 hora 30 minutos', 'temporizador de uma hora e meia'],
    'ru': ['таймер 1 час 30 минут', 'таймер на полтора часа'],
    'ja': ['タイマー1時間30分', 'タイマー1時間半'],
    'ko': ['타이머 1시간 30분', '타이머 한 시간 반'],
    'zh': ['计时1小时30分钟', '计时一个半小时'],
  };
  const five = {
    'de': 'Stell einen Timer auf fünf Minuten',
    'es': 'pon un temporizador de cinco minutos',
    'fr': 'mets un minuteur de cinq minutes',
    'it': 'imposta un timer di cinque minuti',
    'nl': 'zet een timer op vijf minuten',
    'pl': 'ustaw minutnik na pięć minut',
    'pt': 'temporizador de cinco minutos',
    'ru': 'поставь таймер на пять минут',
    'ja': 'タイマー五分',
    'ko': '타이머 오 분',
    'zh': '计时五分钟',
  };
  for (final language in hourAndHalf.keys) {
    test('timers in $language', () {
      for (final said in hourAndHalf[language]!) {
        expect(timer(said, language), 5400, reason: said);
      }
      expect(timer(five[language]!, language), 300, reason: five[language]);
    });
  }

  test('every word the hint names is understood', () {
    const said = {
      'en': ['next', 'back', 'stop', 'timer 5 minutes'],
      'de': ['weiter', 'zurück', 'stopp', 'Timer 5 Minuten'],
      'es': ['siguiente', 'atrás', 'parar', 'temporizador 5 minutos'],
      'fr': ['suivant', 'retour', 'arrête', 'minuteur 5 minutes'],
      'it': ['avanti', 'indietro', 'ferma', 'timer 5 minuti'],
      'nl': ['volgende', 'terug', 'stop', 'timer 5 minuten'],
      'pl': ['dalej', 'wstecz', 'stop', 'minutnik 5 minut'],
      'pt': ['próximo', 'voltar', 'parar', 'temporizador 5 minutos'],
      'ru': ['дальше', 'назад', 'стоп', 'таймер 5 минут'],
      'ja': ['次', '戻る', '停止', 'タイマー5分'],
      'ko': ['다음', '이전', '정지', '타이머 5분'],
      'zh': ['下一步', '返回', '停止', '计时5分钟'],
    };
    for (final MapEntry(key: language, value: words) in said.entries) {
      final arb = jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync()) as Map;
      for (final w in words) {
        expect(arb['cookModeVoiceHint'], contains(w), reason: language);
      }
      expect([for (final w in words) voiceCommandIn(w, language)?.action],
          [VoiceAction.next, VoiceAction.previous, VoiceAction.stopTimer, VoiceAction.startTimer],
          reason: language);
      expect(timer(words.last, language), 300, reason: language);
    }
  });

  test('stopping a timer, and words that only look like commands', () {
    expect(voiceCommandIn('stop the timer', 'en')!.action, VoiceAction.stopTimer);
    expect(voiceCommandIn('cancel the 10 minute timer', 'en')!.action, VoiceAction.stopTimer);
    expect(voiceCommandIn('para el temporizador', 'es')!.action, VoiceAction.stopTimer);
    expect(voiceCommandIn('go back', 'en')!.action, VoiceAction.previous);
    expect(voiceCommandIn('the backyard', 'en'), isNull);
    expect(voiceCommandIn('it takes 10 minutes', 'en'), isNull);
    expect(voiceCommandIn('', 'en'), isNull);
    // English works beside the language of the app.
    expect(voiceCommandIn('next', 'de')!.action, VoiceAction.next);
  });

  test('the language to listen in', () {
    const all = ['en_US', 'en_GB', 'de_AT', 'de_DE', 'pt_PT', 'pt_BR', 'zh-CN'];
    expect(speechLocaleFor('de', all, system: 'en_US'), 'de_DE');
    expect(speechLocaleFor('de', all, system: 'de_AT'), 'de_AT');
    expect(speechLocaleFor('pt', all), 'pt_BR');
    expect(speechLocaleFor('zh', all), 'zh-CN');
    expect(speechLocaleFor('ko', all, system: 'en_US'), isNull);
  });
}
