import 'dart:convert';

class SubTask {
  const SubTask({required this.id, required this.title, this.done = false});

  factory SubTask.fromJson(Map<String, dynamic> json) {
    return SubTask(
      id: json['id'] as String,
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final bool done;

  SubTask copyWith({String? title, bool? done}) =>
      SubTask(id: id, title: title ?? this.title, done: done ?? this.done);

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};
}

class Task {
  const Task({
    required this.id,
    required this.title,
    this.done = false,
    this.subTasks = const [],
    this.eventId,
    this.dueDate,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    final rawSubTasks = json['subTasks'] as List<dynamic>?;
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
      subTasks: rawSubTasks == null
          ? const []
          : rawSubTasks
              .map((e) => SubTask.fromJson(e as Map<String, dynamic>))
              .toList(),
      eventId: json['eventId'] as String?,
      dueDate: json['dueDate'] as String?,
    );
  }

  final String id;
  final String title;
  final bool done;
  final List<SubTask> subTasks;
  final String? eventId;
  final String? dueDate;

  Task copyWith({
    String? title,
    bool? done,
    List<SubTask>? subTasks,
    String? eventId,
    String? dueDate,
  }) =>
      Task(
        id: id,
        title: title ?? this.title,
        done: done ?? this.done,
        subTasks: subTasks ?? this.subTasks,
        eventId: eventId ?? this.eventId,
        dueDate: dueDate ?? this.dueDate,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        if (subTasks.isNotEmpty)
          'subTasks': subTasks.map((s) => s.toJson()).toList(),
        if (eventId != null) 'eventId': eventId,
        if (dueDate != null) 'dueDate': dueDate,
      };

  static List<Task> decodeList(String json) {
    final list = jsonDecode(json) as List<dynamic>;
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String encodeList(List<Task> tasks) {
    return jsonEncode(tasks.map((t) => t.toJson()).toList());
  }
}
