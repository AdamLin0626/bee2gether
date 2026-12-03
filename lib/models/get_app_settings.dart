import 'dart:ui' show Locale, PlatformDispatcher;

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

  /// Match the device's preferred locale to an app language and load it.
  static Future<void> init() async {
    final deviceLanguage = _languageForLocales(
      PlatformDispatcher.instance.locales,
    );
    AppSettingStore.setValue('language', deviceLanguage);
    await I18n.init(deviceLanguage);
    instance.notifyListeners();
  }

  static String _languageForLocales(List<Locale> locales) {
    for (final locale in locales) {
      switch (locale.languageCode.toLowerCase()) {
        case 'en':
          return 'en';
        case 'ja':
        case 'jp':
          return 'jp';
        case 'zh':
          final script = locale.scriptCode?.toLowerCase();
          final region = locale.countryCode?.toUpperCase();
          if (script == 'hans' || region == 'CN' || region == 'SG') {
            return 'zh_CN';
          }
          return 'zh_TW';
      }
    }
    return 'en';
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
