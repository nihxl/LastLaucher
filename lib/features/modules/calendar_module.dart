import 'package:flutter/widgets.dart';
import 'package:last_launcher/features/modules/calendar/screens/calendar_screen.dart';
import 'package:last_launcher/features/modules/launcher_module.dart';

/// Calendar panel.
///
/// Registers as a selectable left/right panel module alongside [NoneModule],
/// [TasksModule], [AIModule], and [PomodoroModule], and is also accessible
/// from the home page.
class CalendarModule extends LauncherModule {
  const CalendarModule();

  @override
  String get id => 'calendar';

  @override
  String displayName(BuildContext context) => 'Calendar';

  @override
  String hintName(BuildContext context) => 'calendar';

  @override
  Widget build(BuildContext context, LauncherModuleProps props) {
    return CalendarScreen(
      calendarState: props.calendarState,
      taskState: props.taskState,
      settingsState: props.settingsState,
    );
  }
}
