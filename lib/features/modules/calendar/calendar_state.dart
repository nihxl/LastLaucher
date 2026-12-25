import 'package:flutter/foundation.dart';
import 'package:last_launcher/features/modules/calendar/calendar_event.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalendarState extends ChangeNotifier {
  CalendarState(this._prefs, this._appChannel) {
    _load();
  }

  static const _key = 'calendar_events';

  final SharedPreferences _prefs;
  final AppChannel _appChannel;
  List<CalendarEvent> _events = [];
  bool _hasSystemPermission = false;

  List<CalendarEvent> get events => List.unmodifiable(_events);
  bool get hasSystemPermission => _hasSystemPermission;

  static String formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  void _load() {
    final json = _prefs.getString(_key);
    if (json != null) {
      try {
        _events = CalendarEvent.decodeList(json);
        _sortEvents();
      } on FormatException {
        debugPrint('Corrupt calendar JSON, resetting');
        _prefs.remove(_key);
      }
    }
    _initSystemSync();
  }

  Future<void> _initSystemSync() async {
    _hasSystemPermission = await _appChannel.hasCalendarPermission();
    if (_hasSystemPermission) {
      await refreshFromSystem();
    } else {
      notifyListeners();
    }
  }

  Future<bool> requestPermissionAndSync() async {
    final granted = await _appChannel.requestCalendarPermission();
    _hasSystemPermission = granted;
    if (granted) {
      await refreshFromSystem();
    } else {
      notifyListeners();
    }
    return granted;
  }

  Future<void> refreshFromSystem() async {
    if (!_hasSystemPermission) return;
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 30));
    final end = now.add(const Duration(days: 365));
    final raw = await _appChannel.getCalendarEvents(
      startMillis: start.millisecondsSinceEpoch,
      endMillis: end.millisecondsSinceEpoch,
    );

    final systemEvents = <CalendarEvent>[];
    final seenKeys = <String>{};
    for (final item in raw) {
      final id = item['id'] as String? ?? '';
      final title = item['title'] as String? ?? '';
      final startMillis = item['startMillis'] as int? ?? 0;
      final allDay = item['allDay'] as bool? ?? false;
      final notes = item['notes'] as String?;
      final reminderMinutes = item['reminderMinutes'] as int?;
      if (id.isEmpty || title.isEmpty) continue;

      final dt = DateTime.fromMillisecondsSinceEpoch(
        startMillis,
        isUtc: allDay,
      );
      final dateStr = formatDate(dt);
      final timeStr = allDay
          ? null
          : '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

      final dedupeKey = '$id|$dateStr';
      if (!seenKeys.add(dedupeKey)) continue;

      systemEvents.add(
        CalendarEvent(
          id: id,
          title: title,
          date: dateStr,
          time: timeStr,
          notes: notes,
          reminderMinutes: reminderMinutes,
          isSystemEvent: true,
        ),
      );
    }

    // Keep any local-only events that haven't been synced, plus live system events.
    final localOnly = _events.where((e) => !e.isSystemEvent).toList();
    _events = [...localOnly, ...systemEvents];
    _sortEvents();
    notifyListeners();
    await _save();
  }

  void _sortEvents() {
    _events.sort((a, b) {
      final cmpDate = a.date.compareTo(b.date);
      if (cmpDate != 0) return cmpDate;
      return (a.time ?? '').compareTo(b.time ?? '');
    });
  }

  Future<void> _save() async {
    await _prefs.setString(_key, CalendarEvent.encodeList(_events));
  }

  List<CalendarEvent> eventsForDate(DateTime date) {
    final key = formatDate(date);
    return _events.where((e) => e.date == key).toList();
  }

  List<CalendarEvent> eventsInRange({String? startDate, String? endDate}) {
    return _events.where((e) {
      if (startDate != null && e.date.compareTo(startDate) < 0) return false;
      if (endDate != null && e.date.compareTo(endDate) > 0) return false;
      return true;
    }).toList();
  }

  (int startMillis, int endMillis, bool allDay) _toMillisRange(
    String date,
    String? time,
  ) {
    final parts = date.split('-');
    final year = int.tryParse(parts.elementAtOrNull(0) ?? '') ?? 2026;
    final month = int.tryParse(parts.elementAtOrNull(1) ?? '') ?? 1;
    final day = int.tryParse(parts.elementAtOrNull(2) ?? '') ?? 1;

    final cleanTime = time?.trim();
    if (cleanTime == null || cleanTime.isEmpty || !cleanTime.contains(':')) {
      final start = DateTime.utc(year, month, day);
      final end = start.add(const Duration(days: 1));
      return (start.millisecondsSinceEpoch, end.millisecondsSinceEpoch, true);
    }

    final timeParts = cleanTime.split(':');
    final hour = int.tryParse(timeParts[0]) ?? 9;
    final minute = int.tryParse(timeParts.elementAtOrNull(1) ?? '') ?? 0;
    final start = DateTime(year, month, day, hour, minute);
    final end = start.add(const Duration(hours: 1));
    return (start.millisecondsSinceEpoch, end.millisecondsSinceEpoch, false);
  }

  Future<CalendarEvent> addEvent({
    required String title,
    required String date,
    String? time,
    String? notes,
    int? reminderMinutes,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedDate = date.trim();
    final cleanTime = time?.trim().isEmpty == true ? null : time?.trim();
    final cleanNotes = notes?.trim().isEmpty == true ? null : notes?.trim();

    String? systemId;
    if (_hasSystemPermission) {
      final (startMillis, endMillis, allDay) =
          _toMillisRange(trimmedDate, cleanTime);
      systemId = await _appChannel.insertCalendarEvent(
        title: trimmedTitle,
        startMillis: startMillis,
        endMillis: endMillis,
        allDay: allDay,
        notes: cleanNotes,
        reminderMinutes: reminderMinutes,
      );
    }

    final event = CalendarEvent(
      id: systemId ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: trimmedTitle,
      date: trimmedDate,
      time: cleanTime,
      notes: cleanNotes,
      reminderMinutes: reminderMinutes,
      isSystemEvent: systemId != null,
    );
    _events.add(event);
    _sortEvents();
    notifyListeners();
    await _save();
    return event;
  }

  Future<bool> removeEvent(String id) async {
    final index = _events.indexWhere((e) => e.id == id);
    if (index == -1) return false;
    final target = _events[index];
    if (target.isSystemEvent && _hasSystemPermission) {
      await _appChannel.deleteCalendarEvent(target.id);
    }
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
    await _save();
    return true;
  }

  CalendarEvent? findEvent(String idOrTitle, {String? date}) {
    final q = idOrTitle.trim();
    for (final e in _events) {
      if (e.id == q) return e;
    }
    final lower = q.toLowerCase();
    for (final e in _events) {
      if ((date == null || e.date == date) && e.title.toLowerCase() == lower) {
        return e;
      }
    }
    for (final e in _events) {
      if ((date == null || e.date == date) &&
          e.title.toLowerCase().contains(lower)) {
        return e;
      }
    }
    return null;
  }

  Future<CalendarEvent?> updateEvent({
    required String id,
    String? title,
    String? date,
    String? time,
    String? notes,
    int? reminderMinutes,
  }) async {
    final index = _events.indexWhere((e) => e.id == id);
    if (index == -1) return null;
    final current = _events[index];
    final updated = current.copyWith(
      title: title?.trim().isNotEmpty == true ? title!.trim() : null,
      date: date?.trim().isNotEmpty == true ? date!.trim() : null,
      time: time?.trim(),
      notes: notes?.trim(),
      reminderMinutes: reminderMinutes,
    );

    if (current.isSystemEvent && _hasSystemPermission) {
      final (startMillis, endMillis, allDay) =
          _toMillisRange(updated.date, updated.time);
      await _appChannel.updateCalendarEvent(
        eventId: current.id,
        title: updated.title,
        startMillis: startMillis,
        endMillis: endMillis,
        allDay: allDay,
        notes: updated.notes,
        reminderMinutes: updated.reminderMinutes,
      );
    }

    _events[index] = updated;
    _sortEvents();
    notifyListeners();
    await _save();
    return updated;
  }

  /// Removes an event by exact ID or case-insensitive title (optionally
  /// filtered by [date]). Returns the removed event, or null if none.
  Future<CalendarEvent?> removeByIdOrTitle(
    String idOrTitle, {
    String? date,
  }) async {
    final match = findEvent(idOrTitle, date: date);
    if (match == null) return null;
    if (match.isSystemEvent && _hasSystemPermission) {
      await _appChannel.deleteCalendarEvent(match.id);
    }
    _events.removeWhere((e) => e.id == match.id);
    notifyListeners();
    await _save();
    return match;
  }
}
