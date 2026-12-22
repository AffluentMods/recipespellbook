// A person's picture: uploads go through the avatar endpoint, https pictures
// load as they are, and anything else (plain http above all) is refused and
// shows the initial.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/ui/widgets/person_avatar.dart';
import 'package:recipespellbook/utils/avatar_url.dart';

void main() {
  test('uploads and https pictures resolve', () {
    expect(resolveAvatarUrlOrNull('user1/pic.jpg'), endsWith('/v1/web/avatar/user1/pic.jpg'));
    expect(resolveAvatarUrlOrNull('https://lh3.googleusercontent.com/a=s96'), 'https://lh3.googleusercontent.com/a=s96');
  });

  test('http, other schemes and odd paths are refused', () {
    for (final bad in ['http://example.com/a.png', 'HTTP://example.com/a.png', 'file:///etc/passwd', 'data:image/png;base64,AA', '//example.com/a.png', '../secret', 'user1/../x', '', '  ']) {
      expect(resolveAvatarUrlOrNull(bad), isNull, reason: bad);
      expect(avatarImage(bad), isNull, reason: bad);
      expect(resolveAvatarUrl(bad), isEmpty, reason: bad);
    }
    expect(avatarImage(null), isNull);
  });

  testWidgets('a refused address shows the initial', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: PersonAvatar(avatarUrl: 'http://example.com/a.png', name: 'julia'),
    ));
    expect(find.text('J'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a picture that does not load shows the initial', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: PersonAvatar(avatarUrl: 'https://example.com/a.png', name: 'Omar'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('O'), findsOneWidget);
  });
}
