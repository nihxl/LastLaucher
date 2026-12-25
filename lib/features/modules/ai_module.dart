import 'package:flutter/widgets.dart';
import 'package:last_launcher/features/modules/launcher_module.dart';
import 'package:last_launcher/features/modules/ai/screens/ai_screen.dart';
import 'package:last_launcher/l10n/app_localizations.dart';

/// AI assistant panel. Chats with NVIDIA Nemotron models via the NIM API.
///
/// Registers as a selectable left/right panel module alongside [NoneModule]
/// and [TasksModule].
class AIModule extends LauncherModule {
  AIModule();

  final GlobalKey<AIScreenState> _key = GlobalKey<AIScreenState>();

  @override
  String get id => 'ai';

  @override
  String displayName(BuildContext context) =>
      AppLocalizations.of(context)!.sectionAI;

  @override
  String hintName(BuildContext context) =>
      AppLocalizations.of(context)!.panelAI;

  @override
  Widget build(BuildContext context, LauncherModuleProps props) {
    return AIScreen(
      key: _key,
      aiState: props.aiState,
      settingsState: props.settingsState,
      appChannel: props.appChannel,
    );
  }

  @override
  bool dismissActions() => _key.currentState?.dismissActions() ?? false;
}
