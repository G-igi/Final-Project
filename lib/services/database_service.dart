import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/character.dart';

/// Serwis lokalnej bazy danych SQLite.
///
/// Pełni rolę pamięci podręcznej (cache) — przechowuje pobrane z API
/// postacie, dzięki czemu aplikacja działa również w trybie offline.
class DatabaseService {
  DatabaseService._privateConstructor();
  static final DatabaseService instance =
      DatabaseService._privateConstructor();

  static Database? _database;
  static const String _tableName = 'characters';

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'rick_and_morty.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY,
            name TEXT NOT NULL,
            status TEXT NOT NULL,
            species TEXT NOT NULL,
            type TEXT NOT NULL,
            gender TEXT NOT NULL,
            originName TEXT NOT NULL,
            locationName TEXT NOT NULL,
            image TEXT NOT NULL,
            episodeCount INTEGER NOT NULL,
            created TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Zapisuje (lub aktualizuje) listę postaci w lokalnej bazie.
  Future<void> cacheCharacters(List<Character> characters) async {
    final db = await database;
    final batch = db.batch();
    for (final character in characters) {
      batch.insert(
        _tableName,
        character.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Zwraca wszystkie zapisane lokalnie postacie (posortowane po id).
  Future<List<Character>> getCachedCharacters() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'id ASC');
    return maps.map((m) => Character.fromMap(m)).toList();
  }

  /// Zwraca pojedynczą postać z cache lub null, jeśli jej nie ma.
  Future<Character?> getCachedCharacterById(int id) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Character.fromMap(maps.first);
  }

  /// Liczba postaci zapisanych w cache.
  Future<int> count() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) AS c FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
