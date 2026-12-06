import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dbPath = join(await getDatabasesPath(), 'islami.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasbeeh (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            zekr TEXT NOT NULL,
            count INTEGER NOT NULL,
            day TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            type TEXT NOT NULL,
            ref TEXT NOT NULL,
            UNIQUE(type, ref)
          )
        ''');
        await db.execute('''
          CREATE TABLE prayer_cache (
            day TEXT PRIMARY KEY,
            payload TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// مفتاح اليوم بالشكل 2026-12-07
  static String dayKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  // ---------------- السبحة ----------------

  Future<void> addTasbeeh({
    required String zekr,
    int count = 1,
    DateTime? date,
  }) async {
    if (count <= 0) return;
    final db = await database;
    await db.insert('tasbeeh', {
      'zekr': zekr,
      'count': count,
      'day': dayKey(date ?? DateTime.now()),
    });
  }

  Future<int> tasbeehTotal({DateTime? date}) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT SUM(count) AS total FROM tasbeeh WHERE day = ?',
      [dayKey(date ?? DateTime.now())],
    );
    final value = rows.isEmpty ? null : rows.first['total'];
    return value == null ? 0 : (value as num).toInt();
  }

  Future<void> clearTasbeeh({DateTime? date}) async {
    final db = await database;
    await db.delete(
      'tasbeeh',
      where: 'day = ?',
      whereArgs: [dayKey(date ?? DateTime.now())],
    );
  }

  // ---------------- المفضلة ----------------

  Future<List<String>> favorites(String type) async {
    final db = await database;
    final rows = await db.query(
      'favorites',
      columns: ['ref'],
      where: 'type = ?',
      whereArgs: [type],
    );
    return rows.map((row) => row['ref'] as String).toList();
  }

  /// بترجع true لو اتضافت، و false لو اتشالت.
  Future<bool> toggleFavorite(String type, String ref) async {
    final db = await database;
    final rows = await db.query(
      'favorites',
      columns: ['id'],
      where: 'type = ? AND ref = ?',
      whereArgs: [type, ref],
    );
    if (rows.isEmpty) {
      await db.insert('favorites', {'type': type, 'ref': ref});
      return true;
    }
    await db.delete('favorites', where: 'id = ?', whereArgs: [rows.first['id']]);
    return false;
  }

  // ---------------- كاش مواقيت الصلاة ----------------

  Future<String?> readPrayerCache(String day) async {
    final db = await database;
    final rows = await db.query(
      'prayer_cache',
      columns: ['payload'],
      where: 'day = ?',
      whereArgs: [day],
    );
    if (rows.isEmpty) return null;
    return rows.first['payload'] as String?;
  }

  Future<void> writePrayerCache(String day, String payload) async {
    final db = await database;
    await db.insert(
      'prayer_cache',
      {'day': day, 'payload': payload},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
