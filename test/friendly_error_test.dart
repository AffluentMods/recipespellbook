import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/l10n/app_localizations_en.dart';
import 'package:recipespellbook/l10n/app_localizations_ja.dart';
import 'package:recipespellbook/services/community_publish_pipeline.dart';
import 'package:recipespellbook/utils/friendly_error.dart';

void main() {
  final en = AppLocalizationsEn();

  test('the user reads what failed and what to do, never the exception', () {
    expect(friendlyError(en, StateError('no such column')), 'Something went wrong. Please try again.');
    expect(friendlyError(en, StateError('x'), what: en.errorSaveFailed), 'Failed to save. Please try again.');
    expect(friendlyError(en, null), en.errorGenericMessage);
  });

  test('no connection and a full device are told apart', () {
    const offline = SocketException('Failed host lookup: api.example.com');
    expect(friendlyError(en, offline), en.errorNetworkMessage);
    expect(friendlyReason(en, offline), en.errorNetworkMessage);
    const full = FileSystemException('write failed', 'a', OSError('No space left on device', 28));
    expect(friendlyError(en, full), en.errorDeviceFull);
    expect(friendlyReason(en, full), en.errorDeviceFull);
  });

  test('Japanese joins the two sentences without a space', () {
    final ja = AppLocalizationsJa();
    expect(friendlyError(ja, 1, what: ja.errorSaveFailed), '${ja.errorSaveFailed}\u3002${ja.errorTryAgainHint}');
  });

  test('the log leaves out what the user wrote', () {
    expect(errorForLog(const FormatException('Unexpected character', "Grandma's secret soup", 3)),
        'FormatException: Unexpected character');
    expect(errorForLog("SqliteException(19): UNIQUE failed, parameters: Grandma's soup"),
        'SqliteException(19): UNIQUE failed,');
    expect(errorForLog('ClientException: closed, uri=https://x.test/?token=abc'), 'ClientException: closed');
    expect(errorForLog('first line\nsecret second line'), 'first line');
  });

  test('a publish the server turns down is explained in the app language', () {
    expect(publishErrorMessage(en, null), en.communityPublishingFailed);
    expect(publishErrorMessage(en, 'Another upload is already in progress'), en.communityPublishServerBusy);
    expect(publishErrorMessage(en, 'Cookbook too large (max 500MB of images)'), en.communityPublishTooLarge);
    expect(publishErrorMessage(en, 'Validation failed'), en.communityPublishingFailed);
  });
}
