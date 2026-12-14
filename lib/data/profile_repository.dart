
import 'package:sqflite/sqflite.dart';

// READ: อ่านเฉพาะกิจกรรมของผู้ใช้ที่เข้าสู่ระบบ
Future<List<Map<String, Object?>>> listActivities(
  Database db,
  String currentUserId,
) async {
  return db.query(
    'activities',
    where: 'user_id = ?',
    whereArgs: [currentUserId],
    orderBy: 'started_at DESC',
  );
}

// CREATE: เพิ่มกิจกรรม โดยกำหนดเจ้าของจาก User ID ของ Session
Future<int> createActivity(
  Database db,
  Map<String, Object?> values,
  String currentUserId,
) async {
  final row = Map<String, Object?>.from(values);
  row.remove('id');
  row['user_id'] = currentUserId;

  return db.insert('activities', row);
}

// UPDATE: แก้ไขเฉพาะกิจกรรมที่เป็นของผู้ใช้
Future<int> updateActivity(
  Database db,
  int id,
  Map<String, Object?> values,
  String currentUserId,
) async {
  final row = Map<String, Object?>.from(values);
  row.remove('id');
  row.remove('user_id');

  return db.update(
    'activities',
    row,
    where: 'id = ? AND user_id = ?',
    whereArgs: [id, currentUserId],
  );
}

// DELETE: ลบเฉพาะกิจกรรมที่เป็นของผู้ใช้
Future<int> deleteActivity(
  Database db,
  int id,
  String currentUserId,
) async {
  return db.delete(
    'activities',
    where: 'id = ? AND user_id = ?',
    whereArgs: [id, currentUserId],
  );
}
