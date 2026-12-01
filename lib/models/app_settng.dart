enum SettingType { editText, switchControl, dropdown }

class AppSetting {
  AppSetting({
    required this.name,
    required this.defaultValue,
    required this.type,
    this.option,
  }) : value = defaultValue;

  /// Key and display name for this setting.
  final String name;

  /// Dart reserves `default`, so the default-value field is named defaultValue.
  final Object? defaultValue;

  /// Determines which control SettingsFrame renders.
  final SettingType type;

  /// Used by dropdown controls; null for editText and switch controls.
  final List<String>? option;

  /// Current in-memory value, initialized from [defaultValue].
  Object? value;
}

class AppSettingStore {
  AppSettingStore._();

  /// Add or edit settings here; the UI is generated from these definitions.
  static final List<AppSetting> settings = [
    AppSetting(
      name: 'A_name',
      defaultValue: 'A',
      type: SettingType.editText,
      option: null,
    ),
    AppSetting(
      name: 'B_name',
      defaultValue: 'B',
      type: SettingType.editText,
      option: null,
    ),
    AppSetting(
      name: 'language',
      defaultValue: 'jp',
      type: SettingType.dropdown,
      option: const ['en', 'zh_TW', 'zh_CN', 'jp'],
    ),
  ];

  static Object? getValue(String name, {Object? defaultValue}) {
    for (final setting in settings) {
      if (setting.name == name) return setting.value;
    }
    return defaultValue;
  }

  static void setValue(String name, Object? value) {
    AppSetting? target;
    for (final setting in settings) {
      if (setting.name == name) {
        target = setting;
        break;
      }
    }

    if (target == null) {
      throw ArgumentError.value(name, 'name', 'Unknown setting');
    }

    switch (target.type) {
      case SettingType.editText:
        if (value is! String) {
          throw ArgumentError.value(value, 'value', 'Expected a String');
        }
        break;
      case SettingType.switchControl:
        if (value is! bool) {
          throw ArgumentError.value(value, 'value', 'Expected a bool');
        }
        break;
      case SettingType.dropdown:
        if (value is! String || !(target.option?.contains(value) ?? false)) {
          throw ArgumentError.value(value, 'value', 'Value is not an option');
        }
        break;
    }

    target.value = value;
  }

  static void resetToDefaults() {
    for (final setting in settings) {
      setting.value = setting.defaultValue;
    }
  }
}
