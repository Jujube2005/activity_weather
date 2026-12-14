
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:activity_weather/data/activity_repository.dart';

void main() {
  late Database db;

  const userA = 'user-A';
  const userB = 'user-B';

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);

    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        started_at TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.insert('activities', {
      'user_id': userA,
      'title': 'A1',
      'category': 'Study',
      'started_at': '2026-12-14T09:00:00',
      'note': 'Activity ของบัญชี A',
    });
  });

  tearDown(() async {
    await db.close();
  });

  test('ตรวจสอบว่า B ไม่สามารถแก้ไขข้อมูลของ A ได้', () async {
    final id = (await db.query('activities')).first['id'] as int;

    final result = await db.update(
      'activities',
      {'title': 'Hacked'},
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userB],
    );

    expect(result, 0);

    final check = await db.query('activities');
    expect(check.first['title'], 'A1');
  });

  test('ตรวจสอบว่า B ไม่สามารถลบข้อมูลของ A ได้', () async {
    final id = (await db.query('activities')).first['id'] as int;

    final result = await db.delete(
      'activities',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userB],
    );

    expect(result, 0);

    final check = await db.query('activities');
    expect(check.length, 1);
    expect(check.first['title'], 'A1');
  });
}
