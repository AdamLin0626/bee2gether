import 'package:flutter/foundation.dart';
import 'database_service.dart';
import 'i18n.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();

  /// 全域單例，方便在任何地方透過 AppSettings.instance 監聽變化
  static final AppSettings instance = AppSettings._();

  // 定義資料庫 Ganeral 表裡的 name_value 常數，避免拼字錯誤
  static const String _keyLanguage = 'language';
  // 未來有其他設定（如主題、音效）可直接往下加：
  // static const String _keyTheme = 'theme';

  /// 取得當前語系（直接從快取同步讀取）
  static String get language =>
      DatabaseService.getValue(_keyLanguage, defaultValue: 'jp');

  /// App 啟動時的統一初始化入口
  static Future<void> init() async {
    await DatabaseService.loadCache();
    await I18n.init(language);
  }

  /// 切換語系：自動寫入 settings.db + 重載 I18n 字典 + 通知全畫面更新
  static Future<void> setLanguage(String newLang) async {
    if (language == newLang) return;

    await DatabaseService.setValue(_keyLanguage, newLang);
    await I18n.init(newLang);
    instance.notifyListeners(); // 觸發整個 App 重新 build
  }
}
