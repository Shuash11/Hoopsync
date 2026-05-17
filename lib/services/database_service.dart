import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/match.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'hoops_sync.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE matches ADD COLUMN quarterData TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE matches ADD COLUMN quarterMinutes INTEGER NOT NULL DEFAULT 12');
    }
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE matches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        homeTeamName TEXT NOT NULL,
        awayTeamName TEXT NOT NULL,
        homeTeamScore INTEGER NOT NULL DEFAULT 0,
        awayTeamScore INTEGER NOT NULL DEFAULT 0,
        homeTeamFouls INTEGER NOT NULL DEFAULT 0,
        awayTeamFouls INTEGER NOT NULL DEFAULT 0,
        period INTEGER NOT NULL DEFAULT 1,
        gameTimeSeconds INTEGER NOT NULL DEFAULT 720,
        shotClock INTEGER NOT NULL DEFAULT 24,
        quarterMinutes INTEGER NOT NULL DEFAULT 12,
        createdAt TEXT NOT NULL,
        quarterData TEXT
      )
    ''');
  }

  Future<int> saveMatch(BasketballMatch match) async {
    final db = await database;
    return await db.insert('matches', match.toMap());
  }

  Future<BasketballMatch?> getMatch(int id) async {
    final db = await database;
    final maps = await db.query('matches', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return BasketballMatch.fromMap(maps.first);
  }

  Future<List<BasketballMatch>> getAllMatches() async {
    final db = await database;
    final maps = await db.query('matches', orderBy: 'createdAt DESC');
    return maps.map((map) => BasketballMatch.fromMap(map)).toList();
  }

  Future<int> updateMatch(BasketballMatch match) async {
    final db = await database;
    return await db.update(
      'matches',
      match.toMap(),
      where: 'id = ?',
      whereArgs: [match.id],
    );
  }

  Future<int> deleteMatch(int id) async {
    final db = await database;
    return await db.delete('matches', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllMatches() async {
    final db = await database;
    await db.delete('matches');
  }
}
