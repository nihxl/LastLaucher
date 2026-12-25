import 'package:flutter/widgets.dart';
import 'package:last_launcher/features/modules/launcher_module.dart';
import 'package:last_launcher/features/modules/pomodoro/screens/pomodoro_screen.dart';

/// Pomodoro timer panel.
///
/// Registers as a selectable left/right panel module alongside [NoneModule],
/// [TasksModule], and [AIModule], and is also accessible from the home page.
class PomodoroModule extends LauncherModule {
  const PomodoroModule();

  @override
  String get id => 'pomodoro';

  @override
  String displayName(BuildContext context) => 'Pomodoro';

  @override
  String hintName(BuildContext context) => 'pomodoro';

  @override
  Widget build(BuildContext context, LauncherModuleProps props) {
    return PomodoroScreen(
      pomodoroState: props.pomodoroState,
      settingsState: props.settingsState,
    );
  }
}
