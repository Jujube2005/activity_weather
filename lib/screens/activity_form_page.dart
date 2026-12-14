import 'package:flutter/material.dart';

import '../data/activity_repository.dart';

class ActivityFormPage extends StatefulWidget {
  final ActivityRepository repository;
  final ActivityRecord? activity;

  const ActivityFormPage({super.key, required this.repository, this.activity});

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedCategory;

  bool _isLoading = false;

  String? _resultMessage;

  bool get _isBusy => _isLoading;

  final List<String> _categories = const [
    'ออกกำลังกาย',
    'การเรียน',
    'พักผ่อน',
    'งานบ้าน',
    'อื่น ๆ',
  ];

  @override
  void initState() {
    super.initState();
    final activity = widget.activity;
    if (activity != null) {
      _titleController.text = activity.title;
      _noteController.text = activity.note ?? '';
      _selectedCategory = activity.category;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _saveDraft() async {
    if (_isBusy) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _resultMessage = null;
    });

    try {
      final note = _noteController.text.trim();
      final activity = widget.activity;
      if (activity == null) {
        await widget.repository.createActivity(
          title: _titleController.text.trim(),
          category: _selectedCategory!,
          note: note.isEmpty ? null : note,
        );
      } else {
        await widget.repository.updateActivity(
          id: activity.id,
          title: _titleController.text.trim(),
          category: _selectedCategory!,
          note: note.isEmpty ? null : note,
        );
      }

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _resultMessage = 'บันทึกไม่สำเร็จ: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.activity == null ? 'เพิ่มกิจกรรม' : 'แก้ไขกิจกรรม'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _titleController,
                  enabled: !_isBusy,
                  decoration: const InputDecoration(
                    labelText: 'ชื่อกิจกรรม',
                    hintText: 'เช่น เดินเล่น',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final title = (value ?? '').trim();

                    if (title.isEmpty) {
                      return 'กรุณาใส่ชื่อกิจกรรม';
                    }

                    if (title.length > 60) {
                      return 'ชื่อต้องไม่เกิน 60 ตัวอักษร';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'เลือกหมวดหมู่',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: _isBusy
                      ? null
                      : (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'กรุณาเลือกหมวดหมู่';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _noteController,
                  enabled: !_isBusy,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'หมายเหตุ',
                    hintText: 'กรอกรายละเอียดเพิ่มเติม',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if ((value ?? '').length > 240) {
                      return 'หมายเหตุต้องไม่เกิน 240 ตัวอักษร';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // 6. แสดงผลลัพธ์
                if (_resultMessage != null) ...[
                  Text(
                    _resultMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isBusy
                            ? null
                            : () {
                                Navigator.pop(context);
                              },
                        child: const Text('ยกเลิก'),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isBusy ? null : _saveDraft,
                        child: Text(
                          widget.activity == null ? 'บันทึก' : 'บันทึกการแก้ไข',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Overlay แสดงสถานะระหว่างทำงาน
          if (_isBusy) ...[
            ModalBarrier(
              color: Colors.black.withValues(alpha: 0.25),
              dismissible: false,
            ),

            Center(
              child: Container(
                width: 230,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isLoading) ...[
                      const CircularProgressIndicator(),
                      const SizedBox(height: 20),
                      const Text(
                        'กำลังบันทึกข้อมูล',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'กรุณารอสักครู่...',
                        style: TextStyle(fontSize: 14),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
