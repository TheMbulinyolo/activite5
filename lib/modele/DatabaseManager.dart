import 'package:activite1/modele/Redacteurs.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseManager {
  static final DatabaseManager instance = DatabaseManager._internal();
  static Database? _database;

  DatabaseManager._internal();

  /// Getter pour accéder à la base de données
  Future<Database> get database async {
    if (_database != null) return _database!;
    await _initDatabase();
    return _database!;
  }

  /// Initialisation de la base
  Future<void> _initDatabase() async {
    _database = await openDatabase(
      join(await getDatabasesPath(), 'redacteurs_database.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT NOT NULL,
            prenom TEXT NOT NULL,
            email TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Inserer un utilisateur dans la db
  Future<void> insertRedacteur(Redacteur redacteur) async {
    final db = await database; // garantit l'initialisation
    await db.insert(
      'redacteurs',
      redacteur.toMap(),
    );
  }


  /// Update un utilisateur 
  Future<void> updateRedacteur(Redacteur redacteur) async {
    final db = await database;
    await db.update(
      'redacteurs', 
      redacteur.toMap(), 
      where: 'id=?',
      whereArgs: [redacteur.id]
    );
  }

  Future<void> deleteRedacteur(id) async {
    final db = await database;
    await db.delete(
      'redacteurs', 
      where: 'id=?',
      whereArgs: [id]
    );
  }

  Future<List<Redacteur>> getAllRedacteurss() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('redacteurs');
    return List.generate(maps.length, (i) {
      return Redacteur(
        id : maps[i]['id'],
        nom: maps[i]['nom'],
        prenom: maps[i]['prenom'],
        email: maps[i]['email']
      );
    });
  }

}