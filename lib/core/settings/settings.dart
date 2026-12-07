import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device settings (never tokens): `shared_preferences` (D-141).
abstract interface class SettingsStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}

class PreferencesSettingsStore implements SettingsStore {
  PreferencesSettingsStore([SharedPreferencesAsync? prefs])
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  @override
  Future<String?> read(String key) => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);
}

class MemorySettingsStore implements SettingsStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => PreferencesSettingsStore(),
);

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// System, light or dark, remembered on the device.
class ThemeModeController extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final saved = await ref.read(settingsStoreProvider).read(_key);
    final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
    if (mode != null && ref.mounted) state = mode;
  }

  Future<void> select(ThemeMode mode) async {
    state = mode;
    await ref.read(settingsStoreProvider).write(_key, mode.name);
  }
}

/// The interface languages (D-169): Vietnamese first, as the web.
const appLocales = [Locale('vi'), Locale('en')];

const _localeKey = 'locale';

/// A saved choice, or Vietnamese when there is none or it is unknown.
Locale parseAppLocale(String? saved) =>
    saved == 'en' ? const Locale('en') : const Locale('vi');

/// The language `main()` read before the first frame, so a Trader who chose
/// English never sees a Vietnamese frame first; null when nothing is saved.
final savedLocaleProvider = Provider<String?>((ref) => null);

/// Reads the saved language; a store that fails leaves the default.
Future<String?> readSavedLocale(SettingsStore store) async {
  try {
    return await store.read(_localeKey);
  } on Object {
    return null;
  }
}

final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

/// Vietnamese or English, remembered on the device (D-169).
class AppLocaleController extends Notifier<Locale> {
  @override
  Locale build() => parseAppLocale(ref.watch(savedLocaleProvider));

  Future<void> select(Locale locale) async {
    state = parseAppLocale(locale.languageCode);
    await ref.read(settingsStoreProvider).write(_localeKey, state.languageCode);
  }
}
