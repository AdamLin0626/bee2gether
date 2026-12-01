import 'package:flutter/foundation.dart';

import 'app_settng.dart';
import 'i18n.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();

  /// Global notifier for settings changes across the app.
  static final AppSettings instance = AppSettings._();

  static String get language => getValue('language', defaultValue: 'jp');

  /// Get a string setting by its key, falling back to the provided default.
  static String getValue(String name, {String defaultValue = ''}) {
    return AppSettingStore.getValue(name, defaultValue: defaultValue)
            ?.toString() ??
        defaultValue;
  }

  /// Initialize translations from the current in-memory language setting.
  static Future<void> init() async {
    await I18n.init(language);
  }

  /// Update a KeyValue setting and notify listeners; no settings DB is used.
  static Future<void> setValue(String name, Object? value) async {
    if (AppSettingStore.getValue(name) == value) return;

    AppSettingStore.setValue(name, value);
    if (name == 'language') {
      await I18n.init(language);
    }

    instance.notifyListeners();
  }

  static Future<void> setLanguage(String newLanguage) =>
      setValue('language', newLanguage);
}
