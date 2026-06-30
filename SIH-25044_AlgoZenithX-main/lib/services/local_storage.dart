import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalStorage {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'predictions.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE predictions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp TEXT NOT NULL,
            crop TEXT NOT NULL,
            season TEXT NOT NULL,
            district TEXT NOT NULL,
            area TEXT NOT NULL,
            yield_tons_per_ha REAL NOT NULL,
            total_tons REAL NOT NULL,
            accuracy REAL,
            irrigation_days INTEGER,
            n_value REAL,
            p_value REAL,
            k_value REAL
          )
        ''');
      },
    );
  }

  static Future<void> savePrediction({
    required String crop,
    required String season,
    required String district,
    required String area,
    required double yieldTonsPerHa,
    required double totalTons,
    double? accuracy,
    int? irrigationDays,
    double? nValue,
    double? pValue,
    double? kValue,
  }) async {
    final db = await database;
    await db.insert('predictions', {
      'timestamp': DateTime.now().toIso8601String(),
      'crop': crop,
      'season': season,
      'district': district,
      'area': area,
      'yield_tons_per_ha': yieldTonsPerHa,
      'total_tons': totalTons,
      'accuracy': accuracy,
      'irrigation_days': irrigationDays,
      'n_value': nValue,
      'p_value': pValue,
      'k_value': kValue,
    });
  }

  static Future<List<Map<String, dynamic>>> getPredictions() async {
    final db = await database;
    return await db.query(
      'predictions',
      orderBy: 'timestamp DESC',
      limit: 50,
    );
  }

  static Future<void> clearPredictions() async {
    final db = await database;
    await db.delete('predictions');
  }
}

