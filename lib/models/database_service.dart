import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  DatabaseService._();

  static Database? _db;
  static final Map<String, String> _cache = {};

  static Future<Database> get database async {
    if (_db != null) return _db!;

    final path = kIsWeb
        ? 'settings.db'
        : join(await getDatabasesPath(), 'settings.db');

    if (!await databaseExists(path)) {
      final data = await rootBundle.load('assets/settings.db');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await databaseFactory.writeDatabaseBytes(path, bytes);
    }

    _db = await openDatabase(path, version: 1);
    return _db!;
  }

  static Future<void> loadCache() async {
    final rows = await (await database).query('Ganeral');
    _cache.clear();

    for (final row in rows) {
      _cache[row['name_value'].toString()] = row['current_value'].toString();
    }
  }

  static String getValue(String key, {String defaultValue = ''}) =>
      _cache[key] ?? defaultValue;

  static Future<void> setValue(String key, String value) async {
    final db = await database;
    await db.update(
      'Ganeral',
      {'current_value': value},
      where: 'name_value = ?',
      whereArgs: [key],
    );
    _cache[key] = value;
  }

  static Future<Map<String, dynamic>?> queryOne(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  }) async {
    final result = await (await database).query(
      table,
      where: where,
      whereArgs: whereArgs,
      limit: 1,
    );
    return result.isEmpty ? null : result.first;
  }

  static Future<List<Map<String, dynamic>>> query(
    String table, {
    String? where,
    List<dynamic>? whereArgs,
  }) async => (await database).query(table, where: where, whereArgs: whereArgs);

  static Future<int> insert(String table, Map<String, dynamic> values) async =>
      (await database).insert(
        table,
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  static Future<int> update(
    String table,
    Map<String, dynamic> values, {
    required String where,
    required List<dynamic> whereArgs,
  }) async => (await database).update(
    table,
    values,
    where: where,
    whereArgs: whereArgs,
  );

  static Future<int> delete(
    String table, {
    required String where,
    required List<dynamic> whereArgs,
  }) async =>
      (await database).delete(table, where: where, whereArgs: whereArgs);

  static Future<List<Map<String, dynamic>>> rawQuery(
    String sql, [
    List<dynamic>? arguments,
  ]) async => (await database).rawQuery(sql, arguments);

  static Future<void> execute(String sql) async {
    await (await database).execute(sql);
  }
}
