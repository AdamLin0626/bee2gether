/// core/i18n/i18n.dart
library;

class I18n {
  I18n._();

  /// 當前語系
  static String language = 'zh_TW';

  /// 翻譯快取
  static final Map<String, String> _dict = {};

  /// 載入語系資料
  static void load({
    required String lang,
    required Map<String, String> translations,
  }) {
    language = lang;

    _dict
      ..clear()
      ..addAll(translations);
  }

  /// 取得翻譯
  static String t(String key) {
    return _dict[key] ?? key;
  }

  /// 是否存在
  static bool contains(String key) {
    return _dict.containsKey(key);
  }

  /// 清除快取
  static void clear() {
    _dict.clear();
  }
}

extension I18nExtension on String {
  String get tr => I18n.t(this);
}