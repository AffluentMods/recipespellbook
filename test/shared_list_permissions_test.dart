// Who may take items off a shared shopping list.
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/services/collab_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('members who can add are not offered to delete', () async {
    SharedPreferences.setMockInitialValues({
      'collabListIds': ['a', 'f', 'r'],
      'collabPermissions': '{"a":"add","f":"full","r":"read"}',
    });
    final collab = CollabService.instance;
    await collab.load();
    expect(collab.canEdit('a'), isTrue);
    expect(collab.canDelete('a'), isFalse);
    expect(collab.canDelete('f'), isTrue);
    expect(collab.canDelete('r'), isFalse);
    expect(collab.canDelete('my own list'), isTrue);
  });
}
