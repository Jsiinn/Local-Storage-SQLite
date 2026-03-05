import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('card_organizer.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Initialize sqflite_ffi for desktop/web platforms
    if (!kIsWeb) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('PRAGMA foreign_keys = ON');

    await db.execute('''
      CREATE TABLE folders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        folder_name TEXT NOT NULL,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        card_name TEXT NOT NULL,
        suit TEXT NOT NULL,
        image_url TEXT NOT NULL,
        folder_id INTEGER NOT NULL,
        FOREIGN KEY (folder_id) REFERENCES folders(id) ON DELETE CASCADE
      )
    ''');

    await _prepopulate(db);
  }

  Future _prepopulate(Database db) async {
    final suits = ['Hearts', 'Spades'];
    final suitSymbols = {'Hearts': 'H', 'Spades': 'S'};
    final cardNames = [
      'Ace', '2', '3', '4', '5', '6', '7',
      '8', '9', '10', 'Jack', 'Queen', 'King'
    ];
    final cardCodes = [
      'A', '2', '3', '4', '5', '6', '7',
      '8', '9', '0', 'J', 'Q', 'K'
    ];

    final now = DateTime.now().toIso8601String();

    for (final suit in suits) {
      final folderId = await db.insert('folders', {
        'folder_name': suit,
        'timestamp': now,
      });

      final symbol = suitSymbols[suit]!;
      for (int i = 0; i < cardNames.length; i++) {
        await db.insert('cards', {
          'card_name': cardNames[i],
          'suit': suit,
          'image_url': 'assets/cards/${cardCodes[i]}${symbol}.png',
          'folder_id': folderId,
        });
      }
    }
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}