import 'package:flutter/foundation.dart';
import 'package:last_launcher/features/modules/tasks/task.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TaskState extends ChangeNotifier {
  TaskState(this._prefs) {
    _load();
  }

  static const _key = 'tasks';
  static const _lastClearKey = 'tasks_last_clear_date';

  final SharedPreferences _prefs;
  List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);

  void _load() {
    final json = _prefs.getString(_key);
    if (json == null) return;
    try {
      _tasks = Task.decodeList(json);
    } on FormatException {
      debugPrint('Corrupt tasks JSON, resetting');
      _prefs.remove(_key);
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_key, Task.encodeList(_tasks));
  }

  Future<Task> addTask(
    String title, {
    List<String> subTaskTitles = const [],
    String? eventId,
    String? dueDate,
  }) async {
    final baseMicros = DateTime.now().microsecondsSinceEpoch;
    final subTasks = [
      for (var i = 0; i < subTaskTitles.length; i++)
        if (subTaskTitles[i].trim().isNotEmpty)
          SubTask(
            id: '${baseMicros}_$i',
            title: subTaskTitles[i].trim(),
          ),
    ];
    final task = Task(
      id: baseMicros.toString(),
      title: title.trim(),
      subTasks: subTasks,
      eventId: eventId?.trim().isEmpty == true ? null : eventId?.trim(),
      dueDate: dueDate?.trim().isEmpty == true ? null : dueDate?.trim(),
    );
    _tasks.insert(0, task);
    notifyListeners();
    await _save();
    return task;
  }

  List<Task> tasksForEvent(String eventId) =>
      _tasks.where((t) => t.eventId == eventId).toList();

  Future<int> removeTasksForEvent(String eventId) async {
    final before = _tasks.length;
    _tasks.removeWhere((t) => t.eventId == eventId);
    final removed = before - _tasks.length;
    if (removed > 0) {
      notifyListeners();
      await _save();
    }
    return removed;
  }

  Future<void> updateDueDateForEvent(String eventId, String newDate) async {
    var changed = false;
    for (var i = 0; i < _tasks.length; i++) {
      if (_tasks[i].eventId == eventId) {
        _tasks[i] = _tasks[i].copyWith(dueDate: newDate);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
      await _save();
    }
  }

  Task? findTask(String idOrTitle) {
    final q = idOrTitle.trim();
    for (final t in _tasks) {
      if (t.id == q) return t;
    }
    final lower = q.toLowerCase();
    for (final t in _tasks) {
      if (t.title.toLowerCase() == lower) return t;
    }
    for (final t in _tasks) {
      if (t.title.toLowerCase().contains(lower)) return t;
    }
    return null;
  }

  Future<bool> addSubTask(String taskId, String title) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1 || title.trim().isEmpty) return false;
    final sub = SubTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
    );
    _tasks[index] = _tasks[index].copyWith(
      subTasks: [..._tasks[index].subTasks, sub],
    );
    notifyListeners();
    await _save();
    return true;
  }

  Future<void> toggleSubTask(String taskId, String subTaskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final updated = _tasks[index].subTasks
        .map((s) => s.id == subTaskId ? s.copyWith(done: !s.done) : s)
        .toList();
    _tasks[index] = _tasks[index].copyWith(subTasks: updated);
    notifyListeners();
    await _save();
  }

  Future<void> removeSubTask(String taskId, String subTaskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final updated =
        _tasks[index].subTasks.where((s) => s.id != subTaskId).toList();
    _tasks[index] = _tasks[index].copyWith(subTasks: updated);
    notifyListeners();
    await _save();
  }

  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(done: !_tasks[index].done);
    notifyListeners();
    await _save();
  }

  Future<void> renameTask(String id, String title) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(title: title);
    notifyListeners();
    await _save();
  }

  Future<void> removeTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> clearCompletedIfNewDay() async {
    final today = _todayKey();
    if (_prefs.getString(_lastClearKey) == today) return;
    await _prefs.setString(_lastClearKey, today);
    if (_tasks.any((t) => t.done)) {
      _tasks.removeWhere((t) => t.done);
      notifyListeners();
      await _save();
    }
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> reorderInGroup(
    int oldIndex,
    int newIndex, {
    required bool done,
  }) async {
    final incompletes = _tasks.where((t) => !t.done).toList();
    final dones = _tasks.where((t) => t.done).toList();
    final group = done ? dones : incompletes;
    if (oldIndex < 0 || oldIndex >= group.length) return;
    if (newIndex > group.length) newIndex = group.length;
    if (newIndex > oldIndex) newIndex--;
    if (oldIndex == newIndex) return;
    final task = group.removeAt(oldIndex);
    group.insert(newIndex, task);
    _tasks = [...incompletes, ...dones];
    notifyListeners();
    await _save();
  }

  /// Replace all tasks with a new list (used when pulling from Obsidian).
  Future<void> replaceTasks(List<Task> tasks) async {
    _tasks = List.from(tasks);
    notifyListeners();
    await _save();
  }

  /// Serializes tasks to a JSON list for backup.
  List<dynamic> toJson() {
    return _tasks.map((t) => t.toJson()).toList();
  }

  /// Replaces all tasks from a JSON list (used when restoring from backup).
  Future<void> fromJson(List<dynamic> json) async {
    _tasks = json
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
    await _save();
  }
}
