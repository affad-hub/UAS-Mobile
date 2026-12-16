import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/panen.dart';

class DbService {
  // Singleton: seluruh aplikasi memakai satu objek yang sama
  DbService._();
  static final DbService instance = DbService._();

  Database? _db;

  // Buka database sekali saja, setelah itu dipakai ulang
  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'tanitech.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE panen(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            komoditas TEXT NOT NULL,
            jumlah_kg REAL NOT NULL,
            harga_per_kg REAL NOT NULL,
            tanggal TEXT NOT NULL,
            status TEXT NOT NULL,
            catatan TEXT
          )
        ''');
      },
    );
  }

  // READ: ambil semua data, terbaru di atas
  Future<List<Panen>> getAll() async {
    final db = await _database;
    final rows = await db.query('panen', orderBy: 'tanggal DESC, id DESC');
    return rows.map(Panen.fromMap).toList();
  }

  // CREATE: id dibuang karena dibuat otomatis oleh SQLite
  Future<int> insert(Panen p) async {
    final db = await _database;
    return db.insert('panen', p.toMap()..remove('id'));
  }

  // UPDATE: data yang diubah dicari lewat id
  Future<int> update(Panen p) async {
    final db = await _database;
    return db.update('panen', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  // DELETE
  Future<int> delete(int id) async {
    final db = await _database;
    return db.delete('panen', where: 'id = ?', whereArgs: [id]);
  }
}