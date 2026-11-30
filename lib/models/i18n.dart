/// core/i18n/i18n.dart
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class I18n {
  I18n._();

  static Database? _db;

  /// 當前語系 (預設 'jp'，支援 'en', 'zh_TW', 'zh_CN', 'jp')
  static String language = '';

  /// 翻譯快取
  static final Map<String, String> _dict = {};

  /// 取得 i18n.db 實例（首次開啟會自動從 assets 複製）
  static Future<Database> get _database async {
    if (_db != null) return _db!;

    final path = kIsWeb
        ? 'i18n.db'
        : join(await getDatabasesPath(), 'i18n.db');

    if (!await databaseExists(path)) {
      // 請確保 pubspec.yaml 的 assets 有宣告此路徑
      final data = await rootBundle.load('assets/i18n.db');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await databaseFactory.writeDatabaseBytes(path, bytes);
    }

    _db = await openDatabase(path, version: 1, readOnly: true);
    return _db!;
  }

  /// 初始化 / 從 i18n.db 載入指定語系
  static Future<void> init([String? lang]) async {
    final targetLang = lang ?? language;
    final db = await _database;
    final rows = await db.query('i18n');

    // 對應資料庫的大寫欄位名稱: EN, ZH_TW, ZH_CN, JP
    final colName = targetLang.toUpperCase();
    final Map<String, String> translations = {};

    for (final row in rows) {
      final key = row['Text']?.toString();
      // 若該語系欄位為空，自動退回使用 EN 欄位
      final val = (row[colName] ?? row['EN'])?.toString();

      if (key != null && val != null) {
        translations[key] = val;
      }
    }

    load(lang: targetLang, translations: translations);
  }

  /// 載入語系資料到記憶體快取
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
