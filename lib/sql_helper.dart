import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart' as path;

class SQLHelper {
  static Future<sql.Database> db() async {
    final dbPath = await sql.getDatabasesPath();
    return sql.openDatabase(
      path.join(dbPath, 'diary_app_v2.db'),
      version: 1,
      onCreate: (sql.Database database, int version) async {
        await database.execute("""CREATE TABLE diaries(
            id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
            feeling TEXT,
            description TEXT,
            imagePath TEXT,
            createdAt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
          )""");

        await database.execute("""CREATE TABLE reminders(
            id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
            dateKey TEXT NOT NULL,
            text TEXT NOT NULL
          )""");
      },
    );
  }

  // --- DIARY SQL FUNCTIONS ---
  static Future<int> createDiary(
      String feeling, String? description, String? imagePath) async {
    final db = await SQLHelper.db();
    final data = {
      'feeling': feeling,
      'description': description,
      'imagePath': imagePath
    };
    return await db.insert('diaries', data,
        conflictAlgorithm: sql.ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, dynamic>>> getDiaries() async {
    final db = await SQLHelper.db();
    return db.query('diaries', orderBy: "id DESC");
  }

  static Future<int> updateDiary(
      int id, String feeling, String? description, String? imagePath) async {
    final db = await SQLHelper.db();
    final data = {
      'feeling': feeling,
      'description': description,
      'imagePath': imagePath,
      // Keeps data uniform without breaking SQLite formatting rules
    };
    return await db.update('diaries', data, where: "id = ?", whereArgs: [id]);
  }

  static Future<void> deleteDiary(int id) async {
    final db = await SQLHelper.db();
    try {
      await db.delete("diaries", where: "id = ?", whereArgs: [id]);
    } catch (err) {
      print("Something went wrong when deleting an item: $err");
    }
  }

  // --- REMINDER SQL FUNCTIONS ---
  static Future<int> saveReminder(int? id, String dateKey, String text) async {
    final db = await SQLHelper.db();
    final data = {'dateKey': dateKey, 'text': text};

    if (id != null) {
      return await db
          .update('reminders', data, where: "id = ?", whereArgs: [id]);
    } else {
      return await db.insert('reminders', data,
          conflictAlgorithm: sql.ConflictAlgorithm.replace);
    }
  }

  static Future<List<Map<String, dynamic>>> getReminders() async {
    final db = await SQLHelper.db();
    return db.query('reminders', orderBy: "id DESC");
  }

  static Future<void> deleteReminder(int id) async {
    final db = await SQLHelper.db();
    try {
      await db.delete("reminders", where: "id = ?", whereArgs: [id]);
    } catch (err) {
      print("Something went wrong when deleting a reminder: $err");
    }
  }
}
