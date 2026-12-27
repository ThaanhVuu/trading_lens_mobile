import 'package:byte_trading_mobile/feature/learn/lesson.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tiến độ học, chỉ lưu trên máy này.
class LearnProgress extends ChangeNotifier {
  LearnProgress(this._prefs) : _done = {...?_prefs.getStringList(_key)};

  static const _key = 'learn_done';

  final SharedPreferences _prefs;
  final Set<String> _done;

  bool quizDone(Lesson lesson) => _done.contains('quiz:${lesson.name}');
  bool taskDone(Lesson lesson) => _done.contains('task:${lesson.name}');
  bool isDone(Lesson lesson) => quizDone(lesson) && taskDone(lesson);

  int get doneCount => Lesson.values.where(isDone).length;

  /// Bài đầu tiên chưa xong; null khi đã học hết.
  Lesson? get next => Lesson.values.where((l) => !isDone(l)).firstOrNull;

  void finishQuiz(Lesson lesson) => _add('quiz:${lesson.name}');
  void finishTask(Lesson lesson) => _add('task:${lesson.name}');

  void _add(String id) {
    if (!_done.add(id)) return;
    _prefs.setStringList(_key, _done.toList());
    notifyListeners();
  }
}
