import 'dart:convert';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/detection.dart';
import '../models/detection_result.dart';

class DetectionHistoryStore {
  DetectionHistoryStore._();

  static final DetectionHistoryStore instance = DetectionHistoryStore._();

  static const _databaseName = 'sawi_detection_history.db';
  static const _historyTable = 'detection_history';

  Database? _database;

  Future<DetectionResult> insert(DetectionResult result) async {
    final database = await _openDatabase();
    final id = await database.insert(_historyTable, {
      'image_bytes': result.imageBytes,
      'detections_json': jsonEncode(
        result.detections.map((detection) => detection.toJson()).toList(),
      ),
      'detected_at': result.detectedAt.toIso8601String(),
    });

    return result.copyWith(id: id);
  }

  Future<List<DetectionResult>> fetchAll() async {
    final database = await _openDatabase();
    final rows = await database.query(
      _historyTable,
      orderBy: 'detected_at DESC',
    );

    return rows.map(_resultFromRow).toList();
  }

  Future<void> deleteById(int id) async {
    final database = await _openDatabase();
    await database.delete(_historyTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final database = await _openDatabase();
    await database.delete(_historyTable);
  }

  Future<Database> _openDatabase() async {
    final cachedDatabase = _database;
    if (cachedDatabase != null) {
      return cachedDatabase;
    }

    final database = await openDatabase(
      p.join(await getDatabasesPath(), _databaseName),
      version: 1,
      onCreate: (database, version) {
        return database.execute('''
          CREATE TABLE $_historyTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            image_bytes BLOB NOT NULL,
            detections_json TEXT NOT NULL,
            detected_at TEXT NOT NULL
          )
        ''');
      },
    );
    _database = database;
    return database;
  }

  DetectionResult _resultFromRow(Map<String, Object?> row) {
    final encodedDetections = jsonDecode(row['detections_json'] as String)
        as List<dynamic>;

    return DetectionResult(
      id: row['id'] as int,
      imageBytes: Uint8List.fromList(row['image_bytes'] as List<int>),
      detections: encodedDetections
          .map(
            (json) => Detection.fromJson(
              Map<String, dynamic>.from(json as Map),
            ),
          )
          .toList(),
      detectedAt: DateTime.parse(row['detected_at'] as String),
    );
  }
}
