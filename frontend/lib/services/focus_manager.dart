import 'dart:async';
import 'package:flutter/foundation.dart';

class StudyTimerManager extends ChangeNotifier {
  static final StudyTimerManager _instance = StudyTimerManager._internal();
  factory StudyTimerManager() => _instance;
  StudyTimerManager._internal();

  Timer? _timer;
  int _seconds = 0;
  bool _isRunning = false;

  int get seconds => _seconds;
  bool get isRunning => _isRunning;

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _seconds++;
      notifyListeners();
    });
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void reset() {
    stop();
    _seconds = 0;
    notifyListeners();
  }
}
