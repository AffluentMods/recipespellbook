// Which photo addresses are accepted from the server, from other people and
// from backups.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/models/recipe_extras.dart';
import 'package:recipespellbook/services/recipe_photos.dart';
import 'package:recipespellbook/utils/photo_paths.dart';

void main() {
  test('only cloud paths and public web addresses are accepted', () {
    expect(safeIncomingPhoto('user1/abc.jpg'), 'user1/abc.jpg');
    expect(safeIncomingPhoto('https://example.com/a.jpg'), 'https://example.com/a.jpg');
    expect(safeIncomingPhoto('http://example.com/a.jpg'), 'https://example.com/a.jpg');
    for (final bad in <Object?>[
      null, '', 7, r'C:\Users\me\a.jpg', 'C:/a.jpg', r'\\host\share', '//host/share', '/etc/passwd', '../a.jpg',
      'user1/..', 'user1/../b', 'assets/logo.png', 'a/b/c.jpg', 'file:///etc/passwd', 'http://localhost/a.jpg',
      'https://10.0.0.1/a.jpg', 'https://me:pw@example.com/a.jpg', r'user1\a.jpg', 'user1/a.jpg?x=1',
    ]) {
      expect(safeIncomingPhoto(bad), isNull, reason: '$bad');
    }
  });

  test('extra photos travel by their cloud copy and keep the file of this device', () async {
    final dir = await Directory.systemTemp.createTemp('rsb_extra_');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/a.jpg')..writeAsBytesSync([1]);
    final here = RecipeExtras(videoUrl: 'https://example.com/v', photos: [
      RecipePhoto(id: 'sent', path: file.path, serverPath: 'user1/a.jpg'),
      RecipePhoto(id: 'waiting', path: file.path),
    ]).encode();

    final sent = RecipeExtras.parse(RecipePhotos.forServer(here));
    expect(sent.photos.single.id, 'sent');
    expect(sent.photos.single.path, isNull);
    expect(sent.videoUrl, 'https://example.com/v');

    final back = RecipeExtras.parse(RecipePhotos.fromServer(
        const RecipeExtras(videoUrl: 'javascript:alert(1)', photos: [
          RecipePhoto(id: 'sent', serverPath: 'user1/a.jpg'),
          RecipePhoto(id: 'new', serverPath: 'user1/b.jpg'),
          RecipePhoto(id: 'bad', path: r'C:\secret.png'),
        ]).encode(),
        here));
    expect([for (final p in back.photos) p.id], ['sent', 'new', 'waiting']);
    expect(back.photos.first.path, file.path);
    expect(back.videoUrl, isNull);
    expect(RecipePhotos.display(back.photos[0]), file.path);
    expect(RecipePhotos.display(back.photos[1]), 'user1/b.jpg');
    expect(RecipePhotos.isWaiting(back.photos[2]), isTrue);
  });
}
