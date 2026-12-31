import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/services/app_updater.dart';

void main() {
  late String iss;
  late String mainCpp;

  setUpAll(() {
    iss = File('windows/installer.iss').readAsStringSync();
    mainCpp = File('windows/runner/main.cpp').readAsStringSync();
  });

  group('windows/installer.iss interactive contract', () {
    test('preserves AppId, executable name, VC runtime check, languages, and protocol registration', () {
      const appId = '{6F1C2B7E-3D4A-4E9B-9B51-7A2E8C5D4F10}';
      expect(kWindowsUninstallKey, contains('${appId}_is1'));
      // Inno Setup escapes only the opening brace of a GUID AppId.
      expect(iss, contains('AppId={$appId'));
      expect(iss, contains('#define AppExe "$kWindowsExecutableName"'));

      expect(iss, contains('msvcp140.dll'));
      expect(iss, contains('vcruntime140.dll'));
      expect(iss, contains('vcruntime140_1.dll'));
      expect(iss, contains('#error'));

      for (final lang in const [
        'english',
        'german',
        'spanish',
        'french',
        'italian',
        'japanese',
        'korean',
        'dutch',
        'polish',
        'brazilianportuguese',
        'russian',
      ]) {
        expect(iss, contains('Name: "$lang"'), reason: lang);
      }

      expect(iss, contains(r'Subkey: "Software\Classes\recipespellbook"'));
      expect(iss, contains('StoreCopyInstalled()'));
      expect(iss, contains('Certum SimplySign'));
      expect(iss, isNot(contains('Not code-signed yet')));
      expect(iss, isNot(contains('Azure Artifact Signing')));
    });

    test('matches single-instance mutex name in windows/runner/main.cpp', () {
      const mutex = r'Local\AffluentLabs.RecipeSpellbook.SingleInstance';
      expect(iss, contains('#define AppMutex "$mutex"'));
      expect(
        mainCpp,
        contains(r'L"Local\\AffluentLabs.RecipeSpellbook.SingleInstance"'),
      );
    });

    test('contains no em dashes or en dashes', () {
      expect(RegExp(r'[\u2010-\u2015\u2212]').hasMatch(iss), isFalse);
    });
  });

  group('windows/installer.iss in-app updater CLI contract', () {
    test('handles every CLI flag emitted by windowsInstallerArgs across all modes', () {
      final reopenArgs = windowsInstallerArgs(
        logPath: r'C:\temp\setup.log',
        relaunch: true,
      );
      final stayArgs = windowsInstallerArgs(
        logPath: r'C:\temp\setup.log',
        relaunch: false,
      );
      final atQuitArgs = windowsInstallerArgs(
        logPath: r'C:\temp\setup.log',
        relaunch: false,
        onQuitPid: 12345,
      );

      final allFlags = <String>{
        for (final arg in [...reopenArgs, ...stayArgs, ...atQuitArgs])
          arg.contains('=') ? '${arg.split('=').first}=' : arg,
      };

      expect(
        allFlags,
        containsAll(const [
          '/VERYSILENT',
          '/SUPPRESSMSGBOXES',
          '/NORESTART',
          '/CLOSEAPPLICATIONS',
          '/NOCLOSEAPPLICATIONS',
          '/FROMAPP',
          '/ONQUIT=',
          '/RELAUNCH',
          '/LOG=',
        ]),
      );

      // Custom flags handled directly in [Code].
      for (final flag in const [
        '/FROMAPP',
        '/ONQUIT=',
        '/RELAUNCH',
        '/CLOSEAPPLICATIONS',
        '/NOCLOSEAPPLICATIONS',
        '/LOG=',
      ]) {
        expect(iss, contains("'$flag'"), reason: 'Missing handler for $flag');
      }

      // Built-in Inno silent/restart/close behaviors configured in [Setup] / [Run].
      expect(iss, contains('WizardSilent'));
      expect(iss, contains('CloseApplications='));
      expect(iss, contains('RestartApplications=no'));
      expect(iss, contains('skipifsilent'));
    });

    test('matches .cancelled and .skipped marker suffixes from app_updater.dart', () {
      const log = r'C:\temp\setup.log';
      final cancelSuffix =
          windowsCancelMarkerFor(log).substring(log.length);
      final skippedSuffix =
          updateSkippedMarkerFor(log).substring(log.length);

      expect(cancelSuffix, '.cancelled');
      expect(skippedSuffix, '.skipped');
      expect(iss, contains("'$cancelSuffix'"));
      expect(iss, contains("'$skippedSuffix'"));
      expect(iss, contains('UpdateCancelledByApp()'));
      expect(iss, contains('MarkUpdateCancelled('));
      expect(iss, contains('MarkInstallAtQuitSkipped('));
    });

    test('skips Store prompt on /FROMAPP and never relaunches on /ONQUIT', () {
      expect(
        iss,
        contains(
          'if (not UpdateRequested()) and (not WizardSilent) and StoreCopyInstalled() then',
        ),
      );
      expect(
        iss,
        contains(
          'Filename: "{app}\\{#AppExe}"; Flags: nowait runasoriginaluser; Check: IsUpdateRelaunch; BeforeInstall: InstallIsDone',
        ),
      );
      expect(
        iss,
        contains(
          "Result := WizardSilent and HasParam('/RELAUNCH') and (not IsInstallAtQuit());",
        ),
      );
      expect(iss, contains('ProcessGoneWithin(Pid, 60000)'));
    });

    test('EndCopiesOfOtherAccounts aborts on WizardSilent instead of killing other sessions', () {
      final start = iss.indexOf('function EndCopiesOfOtherAccounts(): String;');
      expect(start, greaterThanOrEqualTo(0));
      final end = iss.indexOf('procedure InstallBegins();', start);
      expect(end, greaterThan(start));
      final fn = iss.substring(start, end);

      final silentIdx = fn.indexOf('if WizardSilent then');
      final endProcIdx = fn.indexOf('EndProcess(Others[I]);');
      expect(silentIdx, greaterThan(0));
      expect(endProcIdx, greaterThan(silentIdx));
      final silentBlock = fn.substring(silentIdx, fn.indexOf('end;', silentIdx));
      expect(silentBlock, contains('Result :='));
      expect(silentBlock, contains('exit;'));
      expect(silentBlock, isNot(contains('EndProcess')));
      expect(fn, contains('SuppressibleMsgBox('));
    });
  });
}
