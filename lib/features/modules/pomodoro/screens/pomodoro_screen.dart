import 'package:flutter/material.dart';
import 'package:last_launcher/features/modules/pomodoro/pomodoro_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({
    required this.pomodoroState,
    required this.settingsState,
    this.showBackButton = false,
    super.key,
  });

  final PomodoroState pomodoroState;
  final SettingsState settingsState;
  final bool showBackButton;

  Future<void> _showCustomPicker(BuildContext context) async {
    var lockIn = pomodoroState.lockInMinutes;
    var relax = pomodoroState.relaxMinutes;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          Widget durationRow(
            String label,
            int value,
            int min,
            int max,
            ValueChanged<int> onChanged,
          ) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: value > min
                          ? () => setDialogState(() => onChanged(value - 1))
                          : null,
                    ),
                    SizedBox(
                      width: 48,
                      child: Text(
                        '${value}m',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: value < max
                          ? () => setDialogState(() => onChanged(value + 1))
                          : null,
                    ),
                  ],
                ),
              ],
            );
          }

          return AlertDialog(
            title: const Text('Custom Pomodoro'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                durationRow(
                  'Lock-in',
                  lockIn,
                  1,
                  180,
                  (v) => lockIn = v,
                ),
                const SizedBox(height: 8),
                durationRow(
                  'Relax',
                  relax,
                  1,
                  60,
                  (v) => relax = v,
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
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed == true) {
      await pomodoroState.setDurations(
        lockInMinutes: lockIn,
        relaxMinutes: relax,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: settingsState.backgroundColor,
      body: ListenableBuilder(
        listenable: pomodoroState,
        builder: (context, _) {
          final isLockIn = pomodoroState.phase == PomodoroPhase.lockIn;
          final phaseLabel = isLockIn ? 'LOCK IN' : 'RELAX';
          final muted = colorScheme.onSurface.withAlpha(130);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              MediaQuery.of(context).viewPadding.top + 12,
              24,
              MediaQuery.of(context).viewPadding.bottom + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (showBackButton)
                      IconButton(
                        icon: const Icon(Icons.arrow_back, size: 22),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    Text(
                      'Pomodoro',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        pomodoroState.soundUri == 'silent'
                            ? Icons.notifications_off_outlined
                            : Icons.music_note_outlined,
                        size: 20,
                      ),
                      tooltip: 'Alert sound',
                      onPressed: pomodoroState.pickSound,
                    ),
                    Text(
                      'Sessions: ${pomodoroState.completedSessions}',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                  ],
                ),
                const Spacer(),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        phaseLabel,
                        style: TextStyle(
                          fontSize: 14,
                          letterSpacing: 3,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        pomodoroState.formattedRemaining,
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w300,
                          color: colorScheme.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${pomodoroState.lockInMinutes}m lock-in · ${pomodoroState.relaxMinutes}m relax',
                        style: TextStyle(fontSize: 13, color: muted),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton(
                            onPressed: pomodoroState.reset,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colorScheme.onSurface,
                              side: BorderSide(color: colorScheme.outline),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            child: const Text('Reset'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: pomodoroState.isRunning
                                ? pomodoroState.pause
                                : pomodoroState.start,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.onSurface,
                              foregroundColor: colorScheme.surface,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 14,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            child: Text(
                              pomodoroState.isRunning ? 'Pause' : 'Start',
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: pomodoroState.skipPhase,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colorScheme.onSurface,
                              side: BorderSide(color: colorScheme.outline),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            child: const Text('Skip'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in PomodoroPresetList.items)
                      _PresetChip(
                        label: preset.label,
                        selected:
                            pomodoroState.lockInMinutes ==
                                preset.lockInMinutes &&
                            pomodoroState.relaxMinutes == preset.relaxMinutes,
                        onTap: () => pomodoroState.setDurations(
                          lockInMinutes: preset.lockInMinutes,
                          relaxMinutes: preset.relaxMinutes,
                        ),
                      ),
                    _PresetChip(
                      label: 'Custom',
                      selected: !PomodoroPresetList.items.any(
                        (p) =>
                            p.lockInMinutes == pomodoroState.lockInMinutes &&
                            p.relaxMinutes == pomodoroState.relaxMinutes,
                      ),
                      onTap: () => _showCustomPicker(context),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class PomodoroPresetList {
  static const items = PomodoroState.presets;
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colorScheme.onSurface : Colors.transparent,
          border: Border.all(
            color: selected ? colorScheme.onSurface : colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? colorScheme.surface : colorScheme.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
