import 'package:flutter/foundation.dart';

class ActivityStore extends ChangeNotifier {
  final List<String> _titles = [];

  List<String> get titles => List.unmodifiable(_titles);

  void add(String title) {
    _titles.add(title);
    notifyListeners();
  }

  void updateAt(int index, String title) {
    if (index < 0 || index >= _titles.length) return;
    _titles[index] = title;
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _titles.length) return;
    _titles.removeAt(index);
    notifyListeners();
  }


}

    Future<void> fakeSubmit({required bool fail}) async {
    await Future.delayed(const Duration(seconds: 1));

    if (fail) {
      throw Exception('เกิดข้อผิดพลาดในการส่งข้อมูล');
    }
  }

