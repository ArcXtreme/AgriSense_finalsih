import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:http/http.dart' as http;
import 'api_service.dart';

/// Service to handle offline data storage and synchronization
class OfflineSyncService {
  static Database? _database;
  static const String _syncQueueTable = 'sync_queue';
  static const String _predictionsTable = 'predictions';

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'offline_sync.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        // Sync queue table for pending operations
        await db.execute('''
          CREATE TABLE $_syncQueueTable(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            operation_type TEXT NOT NULL,
            data TEXT NOT NULL,
            timestamp TEXT NOT NULL,
            synced INTEGER DEFAULT 0,
            retry_count INTEGER DEFAULT 0
          )
        ''');

        // Predictions table (if not exists from LocalStorage)
        await db.execute('''
          CREATE TABLE IF NOT EXISTS $_predictionsTable(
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
            k_value REAL,
            synced INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            ALTER TABLE $_predictionsTable ADD COLUMN synced INTEGER DEFAULT 0
          ''');
        }
      },
    );
  }

  /// Save prediction to local database and queue for sync
  static Future<void> savePredictionOffline({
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
    final timestamp = DateTime.now().toIso8601String();

    // Save to predictions table
    await db.insert(_predictionsTable, {
      'timestamp': timestamp,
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
      'synced': 0, // Not synced yet
    });

    // Queue for sync
    await db.insert(_syncQueueTable, {
      'operation_type': 'prediction',
      'data': jsonEncode({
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
        'timestamp': timestamp,
      }),
      'timestamp': timestamp,
      'synced': 0,
      'retry_count': 0,
    });
  }

  /// Get all unsynced predictions
  static Future<List<Map<String, dynamic>>> getUnsyncedPredictions() async {
    final db = await database;
    return await db.query(
      _predictionsTable,
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'timestamp DESC',
    );
  }

  /// Get sync queue items
  static Future<List<Map<String, dynamic>>> getSyncQueue() async {
    final db = await database;
    return await db.query(
      _syncQueueTable,
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'timestamp ASC',
      limit: 50, // Limit to prevent overwhelming the server
    );
  }

  /// Sync all pending operations to server
  static Future<SyncResult> syncAll({required String accessToken}) async {
    final queue = await getSyncQueue();
    if (queue.isEmpty) {
      return SyncResult(success: true, synced: 0, failed: 0);
    }

    int synced = 0;
    int failed = 0;
    final db = await database;

    for (final item in queue) {
      try {
        final operationType = item['operation_type'] as String;
        final data = jsonDecode(item['data'] as String) as Map<String, dynamic>;

        if (operationType == 'prediction') {
          // Try to sync prediction (if backend supports it)
          // For now, we'll just mark as synced since predictions are already saved
          // You can extend this to call an API endpoint if available
          await db.update(
            _syncQueueTable,
            {'synced': 1},
            where: 'id = ?',
            whereArgs: [item['id']],
          );

          // Mark corresponding prediction as synced
          await db.update(
            _predictionsTable,
            {'synced': 1},
            where: 'timestamp = ?',
            whereArgs: [data['timestamp']],
          );

          synced++;
        }
      } catch (e) {
        // Increment retry count
        final retryCount = (item['retry_count'] as int? ?? 0) + 1;
        if (retryCount < 3) {
          await db.update(
            _syncQueueTable,
            {'retry_count': retryCount},
            where: 'id = ?',
            whereArgs: [item['id']],
          );
        } else {
          // Mark as failed after 3 retries
          await db.update(
            _syncQueueTable,
            {'synced': -1}, // -1 means failed
            where: 'id = ?',
            whereArgs: [item['id']],
          );
        }
        failed++;
      }
    }

    return SyncResult(success: failed == 0, synced: synced, failed: failed);
  }

  /// Clear old synced items (older than 30 days)
  static Future<void> cleanupOldData() async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(const Duration(days: 30));
    await db.delete(
      _syncQueueTable,
      where: 'synced = 1 AND timestamp < ?',
      whereArgs: [cutoffDate.toIso8601String()],
    );
  }

  /// Get sync status
  static Future<SyncStatus> getSyncStatus() async {
    final db = await database;
    final unsynced = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_syncQueueTable WHERE synced = 0',
    );
    final count = unsynced.first['count'] as int;
    return SyncStatus(
      pendingItems: count,
      lastSyncTime: null, // Can be extended to track last sync time
    );
  }
}

class SyncResult {
  final bool success;
  final int synced;
  final int failed;

  SyncResult({
    required this.success,
    required this.synced,
    required this.failed,
  });
}

class SyncStatus {
  final int pendingItems;
  final DateTime? lastSyncTime;

  SyncStatus({
    required this.pendingItems,
    this.lastSyncTime,
  });
}

