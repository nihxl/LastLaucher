import 'package:flutter/material.dart';
import 'package:last_launcher/app.dart';
import 'package:last_launcher/features/app_drawer/app_list_state.dart';
import 'package:last_launcher/features/home/home_state.dart';
import 'package:last_launcher/features/modules/ai/ai_state.dart';
import 'package:last_launcher/features/modules/calendar/calendar_state.dart';
import 'package:last_launcher/features/modules/pomodoro/pomodoro_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/features/modules/tasks/task_state.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final appChannel = AppChannel()..initialize();
  final homeState = HomeState(prefs);
  final appListState = AppListState(appChannel, prefs);
  final settingsState = SettingsState(prefs);
  final taskState = TaskState(prefs);
  final calendarState = CalendarState(prefs, appChannel);
  final aiState = AIState(
    settingsState: settingsState,
    appChannel: appChannel,
    taskState: taskState,
    calendarState: calendarState,
  );
  final pomodoroState = PomodoroState(prefs, appChannel);
  await appListState.loadApps();
  await homeState.pruneMissing(appListState.installedPackages);

  runApp(
    LastLauncherApp(
      appChannel: appChannel,
      homeState: homeState,
      appListState: appListState,
      settingsState: settingsState,
      taskState: taskState,
      aiState: aiState,
      pomodoroState: pomodoroState,
      calendarState: calendarState,
    ),
  );
}
