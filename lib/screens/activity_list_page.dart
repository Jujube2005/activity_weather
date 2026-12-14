import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/activity_repository.dart';
import '../data/profile_repository.dart';
import '../test/rls_probe_page.dart';
import 'activity_detail_page.dart';
import 'activity_form_page.dart';
import 'profile_page.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage> {
  final ActivityRepository _repository = ActivityRepository();
  final ProfileRepository _profileRepository = ProfileRepository(
    Supabase.instance.client,
  );
  List<ActivityRecord> _activities = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _profileDisplayName;

  @override
  void initState() {
    super.initState();
    _reload();
    _loadProfileDisplayName();
  }

  Future<void> _loadProfileDisplayName() async {
    try {
      final profile = await _profileRepository.readProfile();
      if (!mounted) return;
      final displayName = profile?['display_name'] as String?;
      setState(() {
        _profileDisplayName = displayName?.trim().isNotEmpty == true
            ? displayName!.trim()
            : null;
      });
    } catch (_) {
      // Keep the auth email as a fallback if profile data is unavailable.
    }
  }

  Future<void> _reload() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final activities = await _repository.listActivities();
      if (!mounted) return;
      setState(() => _activities = activities);
    } catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openActivityForm({ActivityRecord? activity}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ActivityFormPage(repository: _repository, activity: activity),
      ),
    );
    if (saved == true && mounted) {
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            activity == null ? 'เพิ่มกิจกรรมสำเร็จ' : 'แก้ไขกิจกรรมสำเร็จ',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _deleteActivity(ActivityRecord activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ลบกิจกรรม'),
        content: Text('ต้องการลบ “${activity.title}” หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _repository.deleteActivity(activity.id);
      await _reload();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('ลบกิจกรรมไม่สำเร็จ: $error')));
    }
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
    if (mounted) _loadProfileDisplayName();
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final accountName =
        _profileDisplayName ?? user?.email ?? user?.id ?? 'ไม่พบผู้ใช้';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('กิจกรรม'),
            Text(
              'กำลังเข้าสู่ระบบ: $accountName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RlsProbePage()),
            ),
            tooltip: 'ทดสอบ RLS',
            icon: const Icon(Icons.security),
          ),
          IconButton(
            onPressed: _openProfile,
            tooltip: 'โปรไฟล์',
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_errorMessage!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _reload,
                      child: const Text('ลองอีกครั้ง'),
                    ),
                  ],
                ),
              ),
            )
          : _activities.isEmpty
          ? const Center(child: Text('ยังไม่มีกิจกรรม'))
          : RefreshIndicator(
              onRefresh: _reload,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _activities.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final activity = _activities[index];
                  final date = activity.startedAt.toLocal().toString();
                  final detail = activity.note?.isNotEmpty == true
                      ? activity.note!
                      : activity.category;

                  return ListTile(
                    title: Text(activity.title),
                    subtitle: Text(
                      '${activity.category} • ${date.substring(0, 16)}',
                    ),
                    onTap: () {
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ActivityDetailPage(
                            activity: {
                              'title': activity.title,
                              'date': date.substring(0, 16),
                              'detail': detail,
                            },
                          ),
                        ),
                      );
                    },
                    trailing: Wrap(
                      spacing: 0,
                      children: [
                        IconButton(
                          tooltip: 'แก้ไข',
                          onPressed: () =>
                              _openActivityForm(activity: activity),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'ลบ',
                          onPressed: () => _deleteActivity(activity),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openActivityForm(),
        tooltip: 'เพิ่มกิจกรรม',
        child: const Icon(Icons.add),
      ),
    );
  }
}
