import 'package:flutter/material.dart';
import 'package:last_launcher/features/modules/calendar/calendar_state.dart';
import 'package:last_launcher/features/modules/tasks/task_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    required this.calendarState,
    required this.taskState,
    required this.settingsState,
    this.showBackButton = false,
    super.key,
  });

  final CalendarState calendarState;
  final TaskState taskState;
  final SettingsState settingsState;
  final bool showBackButton;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _visibleMonth = DateTime(now.year, now.month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  Future<void> _showAddEventDialog() async {
    final titleController = TextEditingController();
    final timeController = TextEditingController();
    final notesController = TextEditingController();
    int? reminderMinutes = 10;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Add event (${CalendarState.formatDate(_selectedDate)})'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: timeController,
                decoration: const InputDecoration(
                  labelText: 'Time (optional, e.g. 14:30)',
                ),
              ),
              TextField(
                controller: notesController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Alert'),
                  DropdownButton<int?>(
                    value: reminderMinutes,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('None')),
                      DropdownMenuItem(value: 0, child: Text('At time')),
                      DropdownMenuItem(value: 10, child: Text('10m before')),
                      DropdownMenuItem(value: 30, child: Text('30m before')),
                      DropdownMenuItem(value: 60, child: Text('1h before')),
                    ],
                    onChanged: (val) =>
                        setDialogState(() => reminderMinutes = val),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && titleController.text.trim().isNotEmpty) {
      await widget.calendarState.addEvent(
        title: titleController.text,
        date: CalendarState.formatDate(_selectedDate),
        time: timeController.text,
        notes: notesController.text,
        reminderMinutes: reminderMinutes,
      );
    }
    titleController.dispose();
    timeController.dispose();
    notesController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final muted = colorScheme.onSurface.withAlpha(130);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final leadingBlanks = firstOfMonth.weekday - 1; // Monday = 0
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    return Scaffold(
      backgroundColor: widget.settingsState.backgroundColor,
      body: ListenableBuilder(
        listenable: Listenable.merge([widget.calendarState, widget.taskState]),
        builder: (context, _) {
          final dayEvents = widget.calendarState.eventsForDate(_selectedDate);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.of(context).viewPadding.top + 8,
              16,
              MediaQuery.of(context).viewPadding.bottom + 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (widget.showBackButton)
                      IconButton(
                        icon: const Icon(Icons.arrow_back, size: 22),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    Text(
                      '${_monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    if (!widget.calendarState.hasSystemPermission)
                      IconButton(
                        icon: const Icon(Icons.sync, size: 20),
                        tooltip: 'Sync Samsung / System Calendar',
                        onPressed: () async {
                          final granted = await widget.calendarState
                              .requestPermissionAndSync();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                granted
                                    ? 'Synced ${widget.calendarState.events.length} events'
                                    : 'Calendar permission denied',
                              ),
                            ),
                          );
                        },
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.refresh, size: 20),
                        tooltip: 'Refresh system calendar',
                        onPressed: () async {
                          await widget.calendarState.refreshFromSystem();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Synced ${widget.calendarState.events.length} events',
                              ),
                            ),
                          );
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _changeMonth(-1),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _changeMonth(1),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final day in _weekDays)
                      Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: muted,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalCells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, index) {
                    final dayNum = index - leadingBlanks + 1;
                    if (dayNum < 1 || dayNum > daysInMonth) {
                      return const SizedBox.shrink();
                    }
                    final cellDate = DateTime(
                      _visibleMonth.year,
                      _visibleMonth.month,
                      dayNum,
                    );
                    final isSelected = cellDate == _selectedDate;
                    final isToday = cellDate == today;
                    final hasEvents =
                        widget.calendarState.eventsForDate(cellDate).isNotEmpty;

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _selectedDate = cellDate),
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colorScheme.onSurface
                              : Colors.transparent,
                          border: isToday && !isSelected
                              ? Border.all(color: colorScheme.outline)
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNum',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isToday || isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isSelected
                                    ? colorScheme.surface
                                    : colorScheme.onSurface,
                              ),
                            ),
                            if (hasEvents)
                              Container(
                                margin: const EdgeInsets.only(top: 2),
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? colorScheme.surface
                                      : colorScheme.onSurface,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      CalendarState.formatDate(_selectedDate),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _showAddEventDialog,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add event'),
                    ),
                  ],
                ),
                Expanded(
                  child: dayEvents.isEmpty
                      ? Center(
                          child: Text(
                            'No events',
                            style: TextStyle(fontSize: 15, color: muted),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: dayEvents.length,
                          itemBuilder: (context, index) {
                            final ev = dayEvents[index];
                            final linkedTasks =
                                widget.taskState.tasksForEvent(ev.id);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  title: Text(
                                    ev.time != null
                                        ? '${ev.time}  ${ev.title}'
                                        : ev.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                  subtitle: (ev.notes != null ||
                                          ev.reminderMinutes != null)
                                      ? Text(
                                          [
                                            if (ev.reminderMinutes != null)
                                              ev.reminderMinutes == 0
                                                  ? 'Alert at time'
                                                  : 'Alert ${ev.reminderMinutes}m before',
                                            if (ev.notes != null) ev.notes!,
                                          ].join(' · '),
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: muted,
                                          ),
                                        )
                                      : null,
                                  trailing: IconButton(
                                    icon: Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: muted,
                                    ),
                                    onPressed: () async {
                                      await widget.calendarState
                                          .removeEvent(ev.id);
                                      await widget.taskState
                                          .removeTasksForEvent(ev.id);
                                    },
                                  ),
                                ),
                                for (final t in linkedTasks)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 16,
                                      bottom: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onTap: () =>
                                              widget.taskState.toggleTask(t.id),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(
                                              t.done
                                                  ? Icons.check_box
                                                  : Icons
                                                      .check_box_outline_blank,
                                              size: 16,
                                              color: colorScheme.onSurface
                                                  .withAlpha(
                                                t.done ? 120 : 200,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            t.title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: colorScheme.onSurface
                                                  .withAlpha(
                                                t.done ? 120 : 200,
                                              ),
                                              decoration: t.done
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
