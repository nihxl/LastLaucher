import 'dart:async';

import 'package:flutter/material.dart';
import 'package:last_launcher/features/app_drawer/app_list_state.dart';
import 'package:last_launcher/features/home/home_state.dart';
import 'package:last_launcher/features/modules/tasks/task_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/l10n/app_localizations.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:last_launcher/shared/data/backup_service.dart';
import 'package:last_launcher/shared/data/obsidian_sync_service.dart';
import 'package:last_launcher/shared/widgets/fade_overflow.dart';

class TaskSettingsScreen extends StatelessWidget {
  const TaskSettingsScreen({
    required this.settingsState,
    required this.taskState,
    required this.homeState,
    required this.appListState,
    required this.appChannel,
    super.key,
  });

  final SettingsState settingsState;
  final TaskState taskState;
  final HomeState homeState;
  final AppListState appListState;
  final AppChannel appChannel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final syncService = ObsidianSyncService(appChannel);
    final backupService = BackupService(appChannel);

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
                    title: Text(l10n.obsidianVaultFolder),
                    subtitle: Text(
                      settingsState.obsidianVaultUri.isNotEmpty
                          ? settingsState.obsidianVaultUri
                          : l10n.obsidianVaultFolderNotSelected,
                    ),
                    onTap: () async {
                      final uri = await appChannel.pickVaultFolder();
                      if (uri != null && uri.isNotEmpty) {
                        await settingsState.setObsidianVaultUri(uri);
                      }
                    },
                    trailing: const Icon(Icons.folder_open),
                  ),
                  const SizedBox(height: 24),
                  _SectionHeader(title: l10n.sectionBackup),
                  ListTile(
                    title: Text(l10n.backupSettings),
                    subtitle: Text(l10n.backupSettingsSubtitle),
                    leading: const Icon(Icons.save),
                    onTap: settingsState.obsidianVaultUri.isEmpty
                        ? null
                        : () async {
                            final hasFolder =
                                settingsState.obsidianVaultUri.isNotEmpty;
                            if (!hasFolder) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.noFolderSelected),
                                ),
                              );
                              return;
                            }
                            final success = await backupService.backup(
                              folderUri: settingsState.obsidianVaultUri,
                              homeState: homeState,
                              taskState: taskState,
                              appListState: appListState,
                              settingsState: settingsState,
                            );
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.backupSuccess),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.backupFailed),
                                ),
                              );
                            }
                          },
                  ),
                  ListTile(
                    title: Text(l10n.restoreSettings),
                    subtitle: Text(l10n.restoreSettingsSubtitle),
                    leading: const Icon(Icons.restore),
                    onTap: settingsState.obsidianVaultUri.isEmpty
                        ? null
                        : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(l10n.restoreSettings),
                              content: Text(l10n.restoreSettingsConfirm),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: Text(l10n.renameDialogCancel),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: Text(l10n.renameDialogSave),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            final success = await backupService.restore(
                              folderUri: settingsState.obsidianVaultUri,
                              homeState: homeState,
                              taskState: taskState,
                              appListState: appListState,
                              settingsState: settingsState,
                            );
                            if (success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.restoreSuccess),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.noBackupFound),
                                ),
                              );
                            }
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
