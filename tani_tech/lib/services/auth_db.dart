import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AuthDb {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'tani_tech_users.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            role TEXT NOT NULL
          )
        ''');

        // Akun bawaan
        await db.insert('users', {
          'username': 'admin',
          'password': 'admin123',
          'role': 'admin',
        });
        await db.insert('users', {
          'username': 'user',
          'password': 'user123',
          'role': 'user',
        });
      },
    );
  }

  static Future<String?> login(String username, String password) async {
    final db = await database;
    final u = username.trim().toLowerCase();

    final hasil = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [u, password],
      limit: 1,
    );

    if (hasil.isEmpty) return null;
    return hasil.first['role'] as String;
  }

  static Future<String?> register(String username, String password) async {
    final db = await database;
    final u = username.trim().toLowerCase();

    if (u == 'admin') return 'Username "admin" tidak dapat digunakan.';

    final cek = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [u],
      limit: 1,
    );
    if (cek.isNotEmpty) return 'Username sudah terdaftar.';

    await db.insert('users', {
      'username': u,
      'password': password,
      'role': 'user',
    });
    return null;
  }
}