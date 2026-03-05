import 'package:sqflite/sqflite.dart';
import '../database_helper.dart';
import '../models/card_model.dart';

class CardRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<CardModel>> getCardsByFolder(int folderId) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        'cards',
        where: 'folder_id = ?',
        whereArgs: [folderId],
        orderBy: 'id ASC',
      );
      return result.map((map) => CardModel.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to load cards: $e');
    }
  }

  Future<CardModel?> getCardById(int id) async {
    try {
      final db = await _dbHelper.database;
      final result =
          await db.query('cards', where: 'id = ?', whereArgs: [id]);
      return result.isNotEmpty ? CardModel.fromMap(result.first) : null;
    } catch (e) {
      throw Exception('Failed to get card: $e');
    }
  }

  Future<int> createCard(CardModel card) async {
    try {
      final db = await _dbHelper.database;
      return await db.insert('cards', card.toMap(),
          conflictAlgorithm: ConflictAlgorithm.abort);
    } catch (e) {
      throw Exception('Failed to create card: $e');
    }
  }

  Future<int> updateCard(CardModel card) async {
    try {
      final db = await _dbHelper.database;
      final rowsAffected = await db.update(
        'cards',
        card.toMap(),
        where: 'id = ?',
        whereArgs: [card.id],
      );
      if (rowsAffected == 0) throw Exception('Card not found');
      return rowsAffected;
    } catch (e) {
      throw Exception('Failed to update card: $e');
    }
  }

  Future<int> deleteCard(int id) async {
    try {
      final db = await _dbHelper.database;
      final rowsAffected =
          await db.delete('cards', where: 'id = ?', whereArgs: [id]);
      if (rowsAffected == 0) throw Exception('Card not found');
      return rowsAffected;
    } catch (e) {
      throw Exception('Failed to delete card: $e');
    }
  }

  Future<List<CardModel>> getAllCards() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query('cards', orderBy: 'suit ASC, id ASC');
      return result.map((map) => CardModel.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to load all cards: $e');
    }
  }
}
