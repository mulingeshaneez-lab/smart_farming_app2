import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smart_farming.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Week 4 Task: Schema Creation with an Explicit Primary Key String field
    await db.execute('''
      CREATE TABLE farmers (
        farmerId TEXT PRIMARY KEY,
        password TEXT,
        location TEXT,
        cropType TEXT
      )
    ''');
  }

  // CRUD: Create (Register Farmer)
  Future<int> registerFarmer(Map<String, dynamic> farmer) async {
    final db = await instance.database;
    return await db.insert(
      'farmers',
      farmer,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // CRUD: Read (Authenticate Farmer Log In Match)
  Future<Map<String, dynamic>?> checkLogin(String farmerId, String password) async {
    final db = await instance.database;
    final maps = await db.query(
      'farmers',
      columns: ['farmerId', 'password', 'location', 'cropType'],
      where: 'farmerId = ? AND password = ?',
      whereArgs: [farmerId, password],
    );

    if (maps.isNotEmpty) {
      return maps.first;
    } else {
      return null;
    }
  }

  // Close Database Session connection safely
  Future close() async {
    final db = await _database;
    if (db != null) {
      await db.close();
    }
  }
}