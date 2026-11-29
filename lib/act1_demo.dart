
import 'package:activity_weather/state/activity_store.dart';
import 'package:flutter/material.dart';


void main() {
  runApp(const MaterialApp(
    home: Scaffold(body: Center(child: Text('ดูผลใน Terminal'))),
  ));
  checkCases();
}

Future<void> checkCases() async {
  for (final fail in [false, true]) {
    try {
      await fakeSubmit(fail: fail);
      print('fail=$fail: สำเร็จ');
    } catch (error) {
      print('fail=$fail: ผิดพลาด $error');
    }
  }
}
