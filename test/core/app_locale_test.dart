import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

class _BrokenStore implements SettingsStore {
  @override
  Future<String?> read(String key) async => throw StateError('no storage');

  @override
  Future<void> write(String key, String value) async {}
}

void main() {
  group('D-169: the interface language', () {
    test('Vietnamese unless English was chosen; anything else is '
        'Vietnamese', () {
      expect(parseAppLocale(null), const Locale('vi'));
      expect(parseAppLocale('vi'), const Locale('vi'));
      expect(parseAppLocale('en'), const Locale('en'));
      expect(parseAppLocale('fr'), const Locale('vi'));
      expect(appLocales, [const Locale('vi'), const Locale('en')]);
    });

    test('the saved choice is read before the first frame and a failing '
        'store leaves the default', () async {
      final store = MemorySettingsStore();
      expect(await readSavedLocale(store), isNull);
      store.values['locale'] = 'en';
      expect(await readSavedLocale(store), 'en');
      expect(await readSavedLocale(_BrokenStore()), isNull);
    });

    test('a choice applies at once and is remembered on the device', () async {
      final store = MemorySettingsStore();
      final container = ProviderContainer(
        overrides: [settingsStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);
      expect(container.read(appLocaleProvider), const Locale('vi'));

      await container
          .read(appLocaleProvider.notifier)
          .select(const Locale('en'));
      expect(container.read(appLocaleProvider), const Locale('en'));
      expect(store.values['locale'], 'en');

      // Read back on the next start.
      final next = ProviderContainer(
        overrides: [
          settingsStoreProvider.overrideWithValue(store),
          savedLocaleProvider.overrideWithValue(await readSavedLocale(store)),
        ],
      );
      addTearDown(next.dispose);
      expect(next.read(appLocaleProvider), const Locale('en'));
    });

    testWidgets('the app asks for the chosen language', (tester) async {
      final transport = FakeTransport();
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            locale: null,
          ),
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await tester.pump();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
        const Locale('vi'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 31));
    });
  });
}
