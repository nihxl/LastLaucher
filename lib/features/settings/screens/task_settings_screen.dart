import 'package:flutter/material.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/l10n/app_localizations.dart';
import 'package:last_launcher/shared/widgets/fade_overflow.dart';

class TaskSettingsScreen extends StatelessWidget {
  const TaskSettingsScreen({required this.settingsState, super.key});

  final SettingsState settingsState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sectionTasks)),
      body: ListenableBuilder(
        listenable: settingsState,
        builder: (context, _) {
          return FadeOverflow(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SwitchListTile(
                  title: Text(l10n.autoShowKeyboard),
                  subtitle: Text(l10n.autoShowKeyboardTasksSubtitle),
                  value: settingsState.autoKeyboardTasks,
                  onChanged: settingsState.setAutoKeyboardTasks,
                ),
                SwitchListTile(
                  title: Text(l10n.removeOnComplete),
                  subtitle: Text(l10n.removeOnCompleteSubtitle),
                  value: settingsState.removeOnComplete,
                  onChanged: settingsState.setRemoveOnComplete,
                ),
                SwitchListTile(
                  title: Text(l10n.clearCompletedDaily),
                  subtitle: Text(l10n.clearCompletedDailySubtitle),
                  value: settingsState.clearCompletedDaily,
                  onChanged: settingsState.setClearCompletedDaily,
                ),
                const SizedBox(height: 24),
                _SectionHeader(title: l10n.sectionObsidianSync),
                SwitchListTile(
                  title: Text(l10n.obsidianSyncEnabled),
                  subtitle: Text(l10n.obsidianSyncEnabledSubtitle),
                  value: settingsState.obsidianSyncEnabled,
                  onChanged: settingsState.setObsidianSyncEnabled,
                ),
                if (settingsState.obsidianSyncEnabled) ...[
                  ListTile(
                    title: Text(l10n.obsidianVaultPath),
                    subtitle: Text(settingsState.obsidianVaultPath),
                    onTap: () async {
                      final controller = TextEditingController(
                        text: settingsState.obsidianVaultPath,
                      );
                      final result = await showDialog<String>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(l10n.obsidianVaultPath),
                          content: TextField(
                            controller: controller,
                            decoration: const InputDecoration(
                              hintText:
                                  '/storage/shared/Documents/Obsidian/Test',
                            ),
                            maxLines: 1,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(l10n.renameDialogCancel),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, controller.text),
                              child: Text(l10n.renameDialogSave),
                            ),
                          ],
                        ),
                      );
                      if (result != null && result.isNotEmpty) {
                        await settingsState.setObsidianVaultPath(result);
                      }
                    },
                  ),
                ],
                SizedBox(height: MediaQuery.of(context).viewPadding.bottom + 8),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
