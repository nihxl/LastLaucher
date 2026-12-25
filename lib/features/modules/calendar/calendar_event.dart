import 'dart:convert';

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    this.time,
    this.notes,
    this.reminderMinutes,
    this.isSystemEvent = false,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      date: json['date'] as String,
      time: json['time'] as String?,
      notes: json['notes'] as String?,
      reminderMinutes: json['reminderMinutes'] as int?,
      isSystemEvent: json['isSystemEvent'] as bool? ?? false,
    );
  }

  final String id;
  final String title;

  /// ISO date string: `YYYY-MM-DD`.
  final String date;

  /// Optional time string, e.g. `14:30`.
  final String? time;

  /// Optional notes or location.
  final String? notes;

  /// Optional reminder lead time in minutes (e.g., 0, 10, 30, 60).
  final int? reminderMinutes;

  /// True when backed by Android's CalendarContract (Samsung/Google Calendar).
  final bool isSystemEvent;

  CalendarEvent copyWith({
    String? title,
    String? date,
    String? time,
    String? notes,
    int? reminderMinutes,
    bool? isSystemEvent,
  }) {
    return CalendarEvent(
      id: id,
      title: title ?? this.title,
      date: date ?? this.date,
      time: time ?? this.time,
      notes: notes ?? this.notes,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      isSystemEvent: isSystemEvent ?? this.isSystemEvent,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      if (time != null && time!.isNotEmpty) 'time': time,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (reminderMinutes != null) 'reminderMinutes': reminderMinutes,
      if (isSystemEvent) 'isSystemEvent': true,
    };
  }

  static List<CalendarEvent> decodeList(String json) {
    final list = jsonDecode(json) as List<dynamic>;
    return list
        .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String encodeList(List<CalendarEvent> events) {
    return jsonEncode(events.map((e) => e.toJson()).toList());
  }
}
