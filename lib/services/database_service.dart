import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/recipe.dart';

class DatabaseService {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'cook_collect.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE recipes (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            servings TEXT,
            time TEXT,
            ingredients TEXT,
            steps TEXT,
            tips TEXT,
            source_url TEXT,
            source_type TEXT,
            saved_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> saveRecipe(Recipe recipe) async {
    final db = await database;
    await db.insert(
      'recipes',
      {
        'id': recipe.id,
        'title': recipe.title,
        'servings': recipe.servings,
        'time': recipe.time,
        'ingredients': jsonEncode(
            recipe.ingredients.map((e) => e.toJson()).toList()),
        'steps': jsonEncode(recipe.steps),
        'tips': jsonEncode(recipe.tips),
        'source_url': recipe.sourceUrl,
        'source_type': recipe.sourceType,
        'saved_at': recipe.savedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Recipe>> getAllRecipes() async {
    final db = await database;
    final rows = await db.query('recipes', orderBy: 'saved_at DESC');
    return rows.map(_rowToRecipe).toList();
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    final db = await database;
    final rows = await db.query(
      'recipes',
      where: 'title LIKE ? OR ingredients LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'saved_at DESC',
    );
    return rows.map(_rowToRecipe).toList();
  }

  Future<void> deleteRecipe(String id) async {
    final db = await database;
    await db.delete('recipes', where: 'id = ?', whereArgs: [id]);
  }

  Recipe _rowToRecipe(Map<String, dynamic> row) {
    return Recipe(
      id: row['id'] as String,
      title: row['title'] as String,
      servings: row['servings'] as String? ?? '',
      time: row['time'] as String? ?? '',
      ingredients: (jsonDecode(row['ingredients'] as String? ?? '[]')
              as List<dynamic>)
          .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      steps: (jsonDecode(row['steps'] as String? ?? '[]') as List<dynamic>)
          .cast<String>(),
      tips: (jsonDecode(row['tips'] as String? ?? '[]') as List<dynamic>)
          .cast<String>(),
      sourceUrl: row['source_url'] as String? ?? '',
      sourceType: row['source_type'] as String? ?? 'Web',
      savedAt: DateTime.parse(row['saved_at'] as String),
    );
  }
}
