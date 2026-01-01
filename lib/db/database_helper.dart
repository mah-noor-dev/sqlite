import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('doggie_database.db');
    return _database!;
  }

  static Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE dogs(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, age INTEGER)',
        );
      },
    );
  }

  static Future<int> insertDog(Map<String, Object?> data) async {
    final db = await database;
    return await db.insert('dogs', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, Object?>>> getDogs() async {
    final db = await database;
    return await db.query('dogs');
  }

  static Future<int> updateDog(Map<String, Object?> data, int id) async {
    final db = await database;
    return await db.update('dogs', data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteDog(int id) async {
    final db = await database;
    return await db.delete('dogs', where: 'id = ?', whereArgs: [id]);
  }
}
