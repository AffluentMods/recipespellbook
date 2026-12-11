import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('autoConvertUnits defaults to true and persists across reloads', () async {
    SharedPreferences.setMockInitialValues({});

    final container1 = ProviderContainer();
    addTearDown(container1.dispose);
    expect(container1.read(settingsProvider).autoConvertUnits, isTrue);

    await container1.read(settingsProvider.notifier).setAutoConvertUnits(false);
    expect(container1.read(settingsProvider).autoConvertUnits, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('auto_convert_units'), isFalse);

    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    container2.read(settingsProvider);
    await pumpEventQueue();
    expect(container2.read(settingsProvider).autoConvertUnits, isFalse);

    await container2.read(settingsProvider.notifier).setAutoConvertUnits(true);
    expect(container2.read(settingsProvider).autoConvertUnits, isTrue);
  });
}
