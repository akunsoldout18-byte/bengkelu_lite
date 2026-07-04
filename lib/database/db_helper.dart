import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  DBHelper._();

  static final DBHelper instance = DBHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();

    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(
      await getDatabasesPath(),
      "bengkelku.db",
    );

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute("DROP TABLE IF EXISTS servis");
        await db.execute("DROP TABLE IF EXISTS kendaraan");
        await _onCreate(db, newVersion);
      },
    );
  }

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await db.execute("""
      CREATE TABLE kendaraan(
        id INTEGER PRIMARY KEY,
        nama TEXT NOT NULL,
        merk TEXT NOT NULL,
        plat TEXT NOT NULL,
        tahun INTEGER NOT NULL
      )
    """);

    await db.execute("""
      CREATE TABLE servis(
        id INTEGER PRIMARY KEY,
        kendaraan_id INTEGER NOT NULL,
        jenis_servis TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        biaya INTEGER NOT NULL
      )
    """);
  }

  //=====================================================
  // KENDARAAN
  //=====================================================

  Future<void> clearKendaraan() async {
    final db = await database;
    await db.delete("kendaraan");
  }

  Future<int> insertKendaraan(
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.insert(
      "kendaraan",
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

 Future<void> replaceAllKendaraan(
  List<Map<String, dynamic>> list,
) async {
  final db = await database;

  await db.transaction((txn) async {

    await txn.delete("kendaraan");

    for (final item in list) {

      await txn.insert(
        "kendaraan",
        {
          "id": int.parse(item["id"].toString()),
          "nama": item["nama"].toString(),
          "merk": item["merk"].toString(),
          "plat": item["plat"].toString(),
          "tahun": int.parse(item["tahun"].toString()),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

    }

  });
}

  Future<List<Map<String, dynamic>>> getKendaraan() async {
    final db = await database;

    return await db.query(
      "kendaraan",
      orderBy: "id DESC",
    );
  }

  Future<int> updateKendaraan(
    int id,
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.update(
      "kendaraan",
      data,
      where: "id=?",
      whereArgs: [id],
    );
  }

  Future<int> deleteKendaraan(
    int id,
  ) async {
    final db = await database;

    return await db.delete(
      "kendaraan",
      where: "id=?",
      whereArgs: [id],
    );
  }

  //=====================================================
  // SERVIS
  //=====================================================

  Future<void> clearServis() async {
    final db = await database;
    await db.delete("servis");
  }

  Future<int> insertServis(
    Map<String, dynamic> data,
  ) async {
    final db = await database;

    return await db.insert(
      "servis",
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceAllServis(
  List<Map<String, dynamic>> list,
) async {
  final db = await database;

  await db.transaction((txn) async {

    await txn.delete("servis");

    for (final item in list) {

      await txn.insert(
        "servis",
        {
          "id": int.parse(item["id"].toString()),
          "kendaraan_id": int.parse(item["kendaraan_id"].toString()),
          "jenis_servis": item["jenis_servis"].toString(),
          "tanggal": item["tanggal"].toString(),
          "biaya": int.parse(item["biaya"].toString()),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

    }

  });
}

  Future<List<Map<String, dynamic>>> getServis() async {
    final db = await database;

    return await db.rawQuery("""
      SELECT
        servis.id,
        servis.kendaraan_id,
        kendaraan.nama,
        kendaraan.merk,
        kendaraan.plat,
        servis.jenis_servis,
        servis.tanggal,
        servis.biaya
      FROM servis
      INNER JOIN kendaraan
      ON kendaraan.id = servis.kendaraan_id
      ORDER BY servis.id DESC
    """);
  }

  Future<int> deleteServis(
    int id,
  ) async {
    final db = await database;

    return await db.delete(
      "servis",
      where: "id=?",
      whereArgs: [id],
    );
  }

  //=====================================================
  // DASHBOARD
  //=====================================================

  Future<int> totalKendaraan() async {
    final db = await database;

    final result = await db.rawQuery(
      "SELECT COUNT(*) total FROM kendaraan",
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> totalServis() async {
    final db = await database;

    final result = await db.rawQuery(
      "SELECT COUNT(*) total FROM servis",
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> totalPendapatan() async {
    final db = await database;

    final result = await db.rawQuery(
      "SELECT IFNULL(SUM(biaya),0) total FROM servis",
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  //=====================================================
  // RESET DATABASE
  //=====================================================

  Future<void> resetDatabase() async {
    final db = await database;

    await db.delete("servis");
    await db.delete("kendaraan");
  }
}