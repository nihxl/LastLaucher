import 'package:flutter/material.dart';
import 'package:last_launcher/features/app_drawer/app_list_state.dart';
import 'package:last_launcher/features/home/home_state.dart';
import 'package:last_launcher/features/modules/tasks/task_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/l10n/app_localizations.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:last_launcher/shared/data/backup_service.dart';
import 'package:last_launcher/shared/widgets/fade_overflow.dart';

class TaskSettingsScreen extends StatefulWidget {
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
  State<TaskSettingsScreen> createState() => _TaskSettingsScreenState();
}

class _TaskSettingsScreenState extends State<TaskSettingsScreen> {
  late final TextEditingController _folderController;

  @override
  void initState() {
    super.initState();
    _folderController = TextEditingController(
      text: widget.settingsState.obsidianVaultUri,
    );
  }

  @override
  void dispose() {
    _folderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final backupService = BackupService(widget.appChannel);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sectionTasks)),
      body: ListenableBuilder(
        listenable: widget.settingsState,
        builder: (context, _) {
          return FadeOverflow(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SwitchListTile(
                  title: Text(l10n.autoShowKeyboard),
                  subtitle: Text(l10n.autoShowKeyboardTasksSubtitle),
                  value: widget.settingsState.autoKeyboardTasks,
                  onChanged: widget.settingsState.setAutoKeyboardTasks,
                ),
                SwitchListTile(
                  title: Text(l10n.removeOnComplete),
                  subtitle: Text(l10n.removeOnCompleteSubtitle),
                  value: widget.settingsState.removeOnComplete,
                  onChanged: widget.settingsState.setRemoveOnComplete,
                ),
                SwitchListTile(
                  title: Text(l10n.clearCompletedDaily),
                  subtitle: Text(l10n.clearCompletedDailySubtitle),
                  value: widget.settingsState.clearCompletedDaily,
                  onChanged: widget.settingsState.setClearCompletedDaily,
                ),
                const SizedBox(height: 24),
                _SectionHeader(title: l10n.sectionObsidianSync),
                SwitchListTile(
                  title: Text(l10n.obsidianSyncEnabled),
                  subtitle: Text(l10n.obsidianSyncEnabledSubtitle),
                  value: widget.settingsState.obsidianSyncEnabled,
                  onChanged: widget.settingsState.setObsidianSyncEnabled,
                ),
                if (widget.settingsState.obsidianSyncEnabled) ...[
                  FutureBuilder<bool>(
                    future: widget.appChannel.isManageExternalStorageGranted(),
                    builder: (context, snapshot) {
                      final granted = snapshot.data ?? false;
                      return Column(
                        children: [
                          if (!granted)
                            ListTile(
                              title: Text(l10n.obsidianVaultFolderPermission),
                              subtitle: Text(
                                l10n.obsidianVaultFolderPermissionSubtitle,
                              ),
                              leading: const Icon(Icons.warning),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () async {
                                await widget.appChannel
                                    .openAllFilesAccessSettings();
                              },
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: TextField(
                              controller: _folderController,
                              decoration: InputDecoration(
                                labelText: l10n.obsidianVaultFolder,
                                hintText: l10n.obsidianVaultFolderHint,
                                border: const OutlineInputBorder(),
                              ),
                              onSubmitted: (value) async {
                                final trimmed = value.trim();
                                if (trimmed.isNotEmpty) {
                                  await widget.settingsState
                                      .setObsidianVaultUri(trimmed);
                                }
                              },
                            ),
                          ),
                          if (widget.settingsState.obsidianVaultUri
                              .isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.check),
                                  label: Text(l10n.obsidianVaultFolderSave),
                                  onPressed: () async {
                                    await widget.settingsState.setObsidianVaultUri(
                                      _folderController.text.trim(),
                                    );
                                  },
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  _SectionHeader(title: l10n.sectionBackup),
                  ListTile(
                    title: Text(l10n.backupSettings),
                    subtitle: Text(l10n.backupSettingsSubtitle),
                    leading: const Icon(Icons.save),
                    onTap:
                        widget.settingsState.obsidianVaultUri.isEmpty
                            ? null
                            : () async {
                                final success =
                                    await backupService.backup(
                                  folderPath:
                                      widget.settingsState.obsidianVaultUri,
                                  homeState: widget.homeState,
                                  taskState: widget.taskState,
                                  appListState: widget.appListState,
                                  settingsState: widget.settingsState,
                                );
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.backupSuccess),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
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
                    onTap:
                        widget.settingsState.obsidianVaultUri.isEmpty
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
                                final success =
                                    await backupService.restore(
                                  folderPath:
                                      widget.settingsState.obsidianVaultUri,
                                  homeState: widget.homeState,
                                  taskState: widget.taskState,
                                  appListState: widget.appListState,
                                  settingsState: widget.settingsState,
                                );
                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.restoreSuccess),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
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
