import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

final databaseProvider = FutureProvider<Database>((ref) async {
  final dbPath = await getDatabasesPath();
  final path = p.join(dbPath, 'halat.db');

  return openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE exercise_activities (
          id TEXT PRIMARY KEY,
          date TEXT NOT NULL,
          exerciseType TEXT NOT NULL,
          duration INTEGER NOT NULL,
          notes TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE exercise_goals (
          id TEXT PRIMARY KEY,
          exerciseType TEXT,
          targetCount INTEGER,
          targetDuration INTEGER,
          period TEXT NOT NULL DEFAULT 'weekly'
        )
      ''');

      await db.execute('''
        CREATE TABLE exercise_types (
          name TEXT PRIMARY KEY
        )
      ''');

      // Insert default exercise types
      for (final type in [
        'Swimming',
        'Cycling',
        'Running',
        'Gym',
        'Walking',
        'Yoga'
      ]) {
        await db.insert('exercise_types', {'name': type});
      }

      await db.execute('''
        CREATE TABLE ai_education_activities (
          id TEXT PRIMARY KEY,
          date TEXT NOT NULL,
          topic TEXT NOT NULL,
          duration INTEGER NOT NULL,
          notes TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE ai_articles (
          id TEXT PRIMARY KEY,
          url TEXT NOT NULL,
          title TEXT NOT NULL,
          summary TEXT NOT NULL DEFAULT '',
          personalNotes TEXT,
          dateAdded TEXT NOT NULL,
          topic TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE ai_education_goals (
          id TEXT PRIMARY KEY,
          targetHoursPerWeek REAL NOT NULL DEFAULT 5.0
        )
      ''');

      await db.execute('''
        CREATE TABLE ai_topics (
          name TEXT PRIMARY KEY
        )
      ''');

      // Insert default AI topics
      for (final topic in [
        'LLMs',
        'Computer Vision',
        'NLP',
        'Reinforcement Learning',
        'MLOps',
        'General AI'
      ]) {
        await db.insert('ai_topics', {'name': topic});
      }

      await db.execute('''
        CREATE TABLE settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
    },
  );
});
