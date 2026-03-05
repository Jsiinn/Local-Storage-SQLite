import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/folder.dart';

class FolderRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Folder>> getAllFolders() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query('folders', orderBy: 'timestamp ASC');
      return result.map((map) => Folder.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to load folders: $e');
    }
  }

  Future<Folder?> getFolderById(int id) async {
    try {
      final db = await _dbHelper.database;
      final result =
          await db.query('folders', where: 'id = ?', whereArgs: [id]);
      return result.isNotEmpty ? Folder.fromMap(result.first) : null;
    } catch (e) {
      throw Exception('Failed to get folder: $e');
    }
  }

  Future<int> createFolder(Folder folder) async {
    try {
      final db = await _dbHelper.database;
      return await db.insert('folders', folder.toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort);
    } catch (e) {
      throw Exception('Failed to create folder: $e');
    }
  }

  Future<int> updateFolder(Folder folder) async {
    try {
      final db = await _dbHelper.database;
      return await db.update(
        'folders',
        folder.toMap(),
        where: 'id = ?',
        whereArgs: [folder.id],
      );
    } catch (e) {
      throw Exception('Failed to update folder: $e');
    }
  }

  Future<int> deleteFolder(int id) async {
    try {
      final db = await _dbHelper.database;
      // ON DELETE CASCADE handles cards automatically
      return await db.delete('folders', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw Exception('Failed to delete folder: $e');
    }
  }

  Future<int> getCardCount(int folderId) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.rawQuery(
          'SELECT COUNT(*) as count FROM cards WHERE folder_id = ?',
          [folderId]);
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      throw Exception('Failed to get card count: $e');
    }
  }
}
