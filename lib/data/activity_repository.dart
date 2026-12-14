import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'activity_database.dart';

class ActivityRecord {
  const ActivityRecord({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.startedAt,
    this.note,
  });

  final int id;
  final String userId;
  final String title;
  final String category;
  final DateTime startedAt;
  final String? note;

  factory ActivityRecord.fromMap(Map<String, Object?> map) {
    return ActivityRecord(
      id: map['id']! as int,
      userId: map['user_id']! as String,
      title: map['title']! as String,
      category: map['category']! as String,
      startedAt: DateTime.parse(map['started_at']! as String),
      note: map['note'] as String?,
    );
  }
}

class ActivityRepository {
  ActivityRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  Future<Database>? _databaseFuture;

  Future<Database> get _database => _databaseFuture ??= openActivityDatabase();

  String get _currentUserId {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('กรุณาเข้าสู่ระบบก่อนใช้งาน');
    }
    return userId;
  }

  Future<List<ActivityRecord>> listActivities() async {
    final userId = _currentUserId;
    final rows = await (await _database).query(
      'activities',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'started_at DESC',
    );
    return rows.map(ActivityRecord.fromMap).toList(growable: false);
  }

  Future<int> createActivity({
    required String title,
    required String category,
    String? note,
  }) async {
    final userId = _currentUserId;
    return (await _database).insert('activities', {
      'user_id': userId,
      'title': title,
      'category': category,
      'started_at': DateTime.now().toIso8601String(),
      'note': note,
    });
  }

  Future<int> updateActivity({
    required int id,
    required String title,
    required String category,
    String? note,
  }) async {
    final userId = _currentUserId;
    return (await _database).update(
      'activities',
      {'title': title, 'category': category, 'note': note},
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<int> deleteActivity(int id) async {
    final userId = _currentUserId;
    return (await _database).delete(
      'activities',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}
