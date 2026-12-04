
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/weather_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();

  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('weatherly.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE saved_weather (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        city TEXT NOT NULL,
        country TEXT NOT NULL,
        temperature REAL NOT NULL,
        feelsLike REAL NOT NULL,
        humidity INTEGER NOT NULL,
        windSpeed REAL NOT NULL,
        description TEXT NOT NULL,
        icon TEXT NOT NULL,
        dateTime INTEGER NOT NULL,
        pressure INTEGER NOT NULL DEFAULT 0,
        visibility INTEGER NOT NULL DEFAULT 0,
        UNIQUE(city, country)
      )
    ''');
  }

  Future<void> _onUpgrade(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE saved_weather ADD COLUMN pressure INTEGER NOT NULL DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE saved_weather ADD COLUMN visibility INTEGER NOT NULL DEFAULT 0',
      );
    }
  }

  Future<int> saveWeather(WeatherModel weather) async {
    final db = await database;

    return await db.insert(
      'saved_weather',
      weather.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<WeatherModel>> getSavedWeather() async {
    final db = await database;

    final result = await db.query(
      'saved_weather',
      orderBy: 'dateTime DESC',
    );

    return result.map((map) => WeatherModel.fromMap(map)).toList();
  }

  Future<int> deleteWeather(String city, String country) async {
    final db = await database;

    return await db.delete(
      'saved_weather',
      where: 'city = ? AND country = ?',
      whereArgs: [city, country],
    );
  }
}
