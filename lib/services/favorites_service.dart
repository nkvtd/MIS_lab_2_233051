import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/meal_summary.dart';

class FavoritesService extends ChangeNotifier {
  FavoritesService._(this._db, List<MealSummary> initial) {
    for (final meal in initial) {
      _favorites[meal.id] = meal;
    }
  }

  /// In-memory instance for tests without opening a native SQLite database.
  @visibleForTesting
  FavoritesService.inMemory() : _db = null;

  final Database? _db;
  final Map<String, MealSummary> _favorites = {};

  static Future<FavoritesService> open() async {
    final dbPath = join(await getDatabasesPath(), 'recipes.db');
    final db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE favorites (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          thumbnail TEXT NOT NULL,
          category TEXT
        )
      '''),
    );
    final rows = await db.query('favorites');
    return FavoritesService._(db, rows.map(MealSummary.fromMap).toList());
  }

  List<MealSummary> get items => List.unmodifiable(_favorites.values);

  bool isFavorite(String mealId) => _favorites.containsKey(mealId);

  Future<void> toggle(MealSummary meal) async {
    final removed = _favorites.remove(meal.id) != null;
    if (!removed) {
      _favorites[meal.id] = meal;
    }
    notifyListeners();

    final db = _db;
    if (db == null) return;
    if (removed) {
      await db.delete('favorites', where: 'id = ?', whereArgs: [meal.id]);
    } else {
      await db.insert(
        'favorites',
        meal.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> close() async => _db?.close();
}
