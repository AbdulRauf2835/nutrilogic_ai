import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../data/models/ai_plan_model.dart';
import '../../data/models/bmi_record_model.dart';
import '../../data/models/user_profile_model.dart';

class DatabaseRepository {
  Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final directory = await getApplicationDocumentsDirectory();
    final dbPath = path.join(directory.path, 'nutrilogic_ai.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY,
            name TEXT,
            age INTEGER,
            gender TEXT,
            unit_preference TEXT,
            activity_level TEXT,
            created_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE bmi_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            bmi REAL,
            category TEXT,
            bmr REAL,
            tdee REAL,
            weight_kg REAL,
            height_cm REAL,
            goal TEXT,
            timestamp TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE ai_plans (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            record_id INTEGER,
            caloric_target TEXT,
            nutritional_focus TEXT,
            exercise_plan TEXT,
            weekly_schedule TEXT,
            motivational_insight TEXT,
            generated_at TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertBmiRecord(BmiRecord record) async {
    try {
      final db = await database;
      return await db.insert('bmi_records', record.toMap());
    } catch (e, stack) {
      debugPrint('insertBmiRecord error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<List<BmiRecord>> getAllBmiRecords() async {
    try {
      final db = await database;
      final rows = await db.query(
        'bmi_records',
        orderBy: 'timestamp DESC',
      );
      return rows.map(BmiRecord.fromMap).toList();
    } catch (e, stack) {
      debugPrint('getAllBmiRecords error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<BmiRecord?> getRecordById(int id) async {
    try {
      final db = await database;
      final rows = await db.query(
        'bmi_records',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) {
        return null;
      }
      return BmiRecord.fromMap(rows.first);
    } catch (e, stack) {
      debugPrint('getRecordById error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<void> deleteRecord(int id) async {
    try {
      final db = await database;
      await db.delete('bmi_records', where: 'id = ?', whereArgs: [id]);
      await db.delete('ai_plans', where: 'record_id = ?', whereArgs: [id]);
    } catch (e, stack) {
      debugPrint('deleteRecord error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<int> insertAiPlan(AiPlan plan) async {
    try {
      final db = await database;
      return await db.insert('ai_plans', plan.toMap());
    } catch (e, stack) {
      debugPrint('insertAiPlan error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<AiPlan?> getAiPlanByRecordId(int recordId) async {
    try {
      final db = await database;
      final rows = await db.query(
        'ai_plans',
        where: 'record_id = ?',
        whereArgs: [recordId],
        limit: 1,
      );
      if (rows.isEmpty) {
        return null;
      }
      return AiPlan.fromMap(rows.first);
    } catch (e, stack) {
      debugPrint('getAiPlanByRecordId error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<void> upsertUserProfile(UserProfile profile) async {
    try {
      final db = await database;
      await db.insert(
        'user_profile',
        profile.toMap(id: 1),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, stack) {
      debugPrint('upsertUserProfile error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }

  Future<UserProfile?> getUserProfile() async {
    try {
      final db = await database;
      final rows = await db.query('user_profile', limit: 1);
      if (rows.isEmpty) {
        return null;
      }
      return UserProfile.fromMap(rows.first);
    } catch (e, stack) {
      debugPrint('getUserProfile error: $e');
      debugPrint(stack.toString());
      rethrow;
    }
  }
}
