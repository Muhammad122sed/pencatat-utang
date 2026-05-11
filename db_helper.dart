import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  initDb() async {
    String path = join(await getDatabasesPath(), "keuangan_pro.db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // 1. TABEL HUTANG
        await db.execute('''
        CREATE TABLE catatan (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT,
          jumlah INTEGER,
          tanggal TEXT
        )
      ''');

        // 2. TABEL PENGELUARAN HARIAN
        await db.execute('''
        CREATE TABLE harian (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          item TEXT,
          jumlah INTEGER,
          tanggal TEXT
        )
      ''');

        // 3. TABEL PENGELUARAN BULANAN
        await db.execute('''
        CREATE TABLE bulanan (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          keterangan TEXT,
          jumlah INTEGER,
          bulan TEXT
        )
      ''');
      },
    );
  }

  // --- FUNGSI UNTUK TABEL HUTANG ---
  Future<int> insertHutang(Map<String, dynamic> data) async {
    var dbClient = await db;
    return await dbClient.insert("catatan", data);
  }

  Future<List<Map<String, dynamic>>> getHutang() async {
    var dbClient = await db;
    return await dbClient.query("catatan", orderBy: "id DESC");
  }

  Future<int> deleteHutang(int id) async {
    var dbClient = await db;
    return await dbClient.delete("catatan", where: "id = ?", whereArgs: [id]);
  }

  // --- FUNGSI UNTUK TABEL HARIAN ---
  Future<int> insertHarian(Map<String, dynamic> data) async {
    var dbClient = await db;
    return await dbClient.insert("harian", data);
  }

  Future<List<Map<String, dynamic>>> getHarian() async {
    var dbClient = await db;
    return await dbClient.query("harian", orderBy: "id DESC");
  }

  Future<int> deleteHarian(int id) async {
    var dbClient = await db;
    return await dbClient.delete("harian", where: "id = ?", whereArgs: [id]);
  }

  // --- FUNGSI UNTUK TABEL BULANAN ---
  Future<int> insertBulanan(Map<String, dynamic> data) async {
    var dbClient = await db;
    return await dbClient.insert("bulanan", data);
  }

  Future<List<Map<String, dynamic>>> getBulanan() async {
    var dbClient = await db;
    return await dbClient.query("bulanan", orderBy: "id DESC");
  }

  Future<int> deleteBulanan(int id) async {
    var dbClient = await db;
    return await dbClient.delete("bulanan", where: "id = ?", whereArgs: [id]);
  }
}
