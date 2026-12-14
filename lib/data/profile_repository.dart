
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _client;

  ProfileRepository(this._client);

  // ตรวจสอบผู้ใช้ที่เข้าสู่ระบบ
  String get _currentUserId {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('กรุณาเข้าสู่ระบบก่อนใช้งาน');
    }

    return user.id;
  }

  // CREATE: สร้างข้อมูล Profile
  Future<void> createProfile({
    required String name,
    String? city,
  }) async {
    final userId = _currentUserId;

    await _client.from('profiles').insert({
      'id': userId,
      'display_name': name,
      'preferred_city': city,
    });
  }

  // READ: อ่านข้อมูล Profile
  Future<Map<String, dynamic>?> readProfile() async {
    final userId = _currentUserId;

    return await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
  }

  // UPDATE: แก้ไขข้อมูล Profile
  Future<void> updateProfile({
    required String name,
    String? city,
  }) async {
    final userId = _currentUserId;

    await _client
        .from('profiles')
        .update({
          'display_name': name,
          'preferred_city': city,
        })
        .eq('id', userId);
  }

  // DELETE: ลบข้อมูล Profile
  Future<void> deleteProfile() async {
    final userId = _currentUserId;

    await _client
        .from('profiles')
        .delete()
        .eq('id', userId);
  }

  // CREATE หรือ UPDATE: บันทึกข้อมูล Profile
  Future<void> saveProfile({
    required String name,
    String? city,
  }) async {
    final userId = _currentUserId;

    await _client.from('profiles').upsert({
      'id': userId,
      'display_name': name,
      'preferred_city': city,
    });
  }
}
