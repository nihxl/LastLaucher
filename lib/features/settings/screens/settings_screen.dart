import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:last_launcher/features/app_drawer/app_list_state.dart';
import 'package:last_launcher/features/home/home_state.dart';
import 'package:last_launcher/features/modules/launcher_module.dart';
import 'package:last_launcher/features/modules/tasks/task_state.dart';
import 'package:last_launcher/features/settings/screens/about_screen.dart';
import 'package:last_launcher/features/settings/screens/hidden_apps_screen.dart';
import 'package:last_launcher/features/settings/screens/task_settings_screen.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/l10n/app_localizations.dart';
import 'package:last_launcher/shared/data/ai_models.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:last_launcher/shared/widgets/fade_overflow.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _store = String.fromEnvironment('STORE', defaultValue: 'playstore');

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.settingsState,
    required this.appListState,
    required this.homeState,
    required this.taskState,
    required this.appChannel,
    super.key,
  });

  final SettingsState settingsState;
  final AppListState appListState;
  final HomeState homeState;
  final TaskState taskState;
  final AppChannel appChannel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  bool _isDefaultLauncher = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshDefault();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshDefault();
  }

  Future<void> _refreshDefault() async {
    final value = await widget.appChannel.isDefaultLauncher();
    if (mounted) setState(() => _isDefaultLauncher = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsState = widget.settingsState;
    final appListState = widget.appListState;
    final homeState = widget.homeState;
    final appChannel = widget.appChannel;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListenableBuilder(
        listenable: settingsState,
        builder: (context, _) {
          final searchOnly = settingsState.searchOnly;

          return FadeOverflow(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _SectionHeader(title: l10n.sectionAppearance),
                _ThemeListTile(
                  themeValue: settingsState.themeValue,
                  onChanged: settingsState.setTheme,
                ),
                _BackgroundColorListTile(
                  color: settingsState.backgroundColor,
                  onChanged: settingsState.setBackgroundColor,
                ),
                SwitchListTile(
                  title: Text(l10n.hideStatusBar),
                  subtitle: Text(l10n.hideStatusBarSubtitle),
                  value: settingsState.hideStatusBar,
                  onChanged: settingsState.setHideStatusBar,
                ),
                SwitchListTile(
                  title: Text(l10n.showHints),
                  subtitle: Text(l10n.showHintsSubtitle),
                  value: settingsState.showHints,
                  onChanged: settingsState.setShowHints,
                ),
                _SectionHeader(title: l10n.sectionHome),
                if (!_isDefaultLauncher)
                  ListTile(
                    title: Text(l10n.setAsDefault),
                    subtitle: Text(l10n.setAsDefaultSubtitle),
                    onTap: appChannel.requestDefaultLauncher,
                  ),
                SwitchListTile(
                  title: Text(l10n.lockLayout),
                  subtitle: Text(l10n.lockLayoutSubtitle),
                  value: settingsState.locked,
                  onChanged: settingsState.setLocked,
                ),
                SwitchListTile(
                  title: Text(l10n.doubleTapToSleep),
                  subtitle: Text(l10n.doubleTapToSleepSubtitle),
                  value: settingsState.doubleTapToSleep,
                  onChanged: settingsState.setDoubleTapToSleep,
                ),
                _PanelListTile(
                  title: l10n.leftOfHome,
                  current: settingsState.leftPanel,
                  onChanged: settingsState.setLeftPanel,
                ),
                _PanelListTile(
                  title: l10n.rightOfHome,
                  current: settingsState.rightPanel,
                  onChanged: settingsState.setRightPanel,
                ),
                if (settingsState.tasksEnabled) ...[
                  _SectionHeader(title: l10n.sectionModules),
                  ListTile(
                    title: Text(l10n.sectionTasks),
                    onTap: () {
                      Navigator.of(context).push(
                        PageRouteBuilder<void>(
                          pageBuilder: (_, __, ___) =>
                              TaskSettingsScreen(
                            settingsState: settingsState,
                            taskState: widget.taskState,
                            homeState: widget.homeState,
                            appListState: widget.appListState,
                            appChannel: appChannel,
                          ),
                          transitionDuration: Duration.zero,
                          reverseTransitionDuration: Duration.zero,
                        ),
                      );
                    },
                  ),
                ],
                _SectionHeader(title: l10n.sectionAppDrawer),
                ListenableBuilder(
                  listenable: Listenable.merge([appListState, homeState]),
                  builder: (context, _) {
                    String compoundKey(String pkg, bool isWork) =>
                        '$pkg|$isWork';
                    final hiddenPackages = <String>{
                      ...appListState.hiddenApps.map(
                        (a) => compoundKey(a.packageName, a.isWorkApp),
                      ),
                      if (settingsState.hidePinnedFromDrawer)
                        ...homeState.pinnedApps.map(
                          (a) => compoundKey(a.packageName, a.isWorkApp),
                        ),
                    };
                    final hasWorkApps = appListState.workPackages.isNotEmpty;
                    final hidePersonal =
                        settingsState.hidePersonalWhenWorkActive && hasWorkApps;
                    final count = hidePersonal
                        ? hiddenPackages
                              .where((k) => k.endsWith('|true'))
                              .length
                        : hasWorkApps
                        ? hiddenPackages.length
                        : hiddenPackages
                              .where((k) => !k.endsWith('|true'))
                              .length;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.visibility_off_outlined),
                          title: Text(l10n.hiddenApps),
                          subtitle: Text(
                            count == 0
                                ? l10n.hiddenAppsNone
                                : l10n.hiddenAppsCount(count),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              PageRouteBuilder<void>(
                                pageBuilder: (_, __, ___) => HiddenAppsScreen(
                                  appListState: appListState,
                                  homeState: homeState,
                                  settingsState: settingsState,
                                  onLaunch: appChannel.launchApp,
                                  onOpenAppInfo: appChannel.openAppInfo,
                                ),
                                transitionDuration: Duration.zero,
                                reverseTransitionDuration: Duration.zero,
                              ),
                            );
                          },
                        ),
                        SwitchListTile(
                          title: Text(l10n.hidePinnedApps),
                          subtitle: Text(l10n.hidePinnedAppsSubtitle),
                          value: settingsState.hidePinnedFromDrawer,
                          onChanged: settingsState.setHidePinnedFromDrawer,
                        ),
                      ],
                    );
                  },
                ),
                _SectionHeader(title: l10n.sectionSearch),
                SwitchListTile(
                  title: Text(l10n.includeHiddenInSearch),
                  subtitle: Text(l10n.includeHiddenInSearchSubtitle),
                  value: settingsState.includeHiddenInSearch,
                  onChanged: (value) {
                    settingsState.setIncludeHiddenInSearch(value);
                    appListState.applyPrefs(settingsState.searchPrefs);
                  },
                ),
                SwitchListTile(
                  title: Text(l10n.matchOriginalName),
                  subtitle: Text(l10n.matchOriginalNameSubtitle),
                  value: settingsState.matchOriginalName,
                  onChanged: (value) {
                    settingsState.setMatchOriginalName(value);
                    appListState.applyPrefs(settingsState.searchPrefs);
                  },
                ),
                SwitchListTile(
                  title: Text(l10n.searchOnlyMode),
                  subtitle: Text(l10n.searchOnlyModeSubtitle),
                  value: searchOnly,
                  onChanged: settingsState.setSearchOnly,
                ),
                SwitchListTile(
                  title: Text(l10n.autoShowKeyboard),
                  subtitle: Text(l10n.autoShowKeyboardAppsSubtitle),
                  value: searchOnly || settingsState.autoKeyboard,
                  onChanged: searchOnly ? null : settingsState.setAutoKeyboard,
                ),
                SwitchListTile(
                  title: Text(l10n.autoLaunchOnMatch),
                  subtitle: Text(l10n.autoLaunchOnMatchSubtitle),
                  value: searchOnly || settingsState.autoLaunch,
                  onChanged: searchOnly ? null : settingsState.setAutoLaunch,
                ),
                SwitchListTile(
                  title: Text(l10n.extraChar),
                  subtitle: Text(l10n.extraCharSubtitle),
                  value:
                      !searchOnly &&
                      settingsState.autoLaunch &&
                      settingsState.extraChar,
                  onChanged: searchOnly || !settingsState.autoLaunch
                      ? null
                      : settingsState.setExtraChar,
                ),
                SwitchListTile(
                  title: Text(l10n.quickLaunchHints),
                  subtitle: Text(l10n.quickLaunchHintsSubtitle),
                  value:
                      !searchOnly &&
                      settingsState.autoLaunch &&
                      settingsState.quickLaunchHints,
                  onChanged: searchOnly || !settingsState.autoLaunch
                      ? null
                      : settingsState.setQuickLaunchHints,
                ),
                if (appListState.hasWorkProfile) ...[
                  _SectionHeader(title: l10n.sectionWork),
                  SwitchListTile(
                    title: Text(l10n.hidePersonalWhenWorkActive),
                    subtitle: Text(l10n.hidePersonalWhenWorkActiveSubtitle),
                    value: settingsState.hidePersonalWhenWorkActive,
                    onChanged: (value) {
                      settingsState.setHidePersonalWhenWorkActive(value);
                      appListState.applyPrefs(settingsState.searchPrefs);
                    },
                  ),
                  SwitchListTile(
                    title: Text(l10n.showWorkAppDot),
                    subtitle: Text(l10n.showWorkAppDotSubtitle),
                    value: settingsState.showWorkAppDot,
                    onChanged: settingsState.hidePersonalWhenWorkActive
                        ? null
                        : settingsState.setShowWorkAppDot,
                  ),
                  SwitchListTile(
                    title: Text(l10n.showWorkAppDotOnHome),
                    subtitle: Text(l10n.showWorkAppDotOnHomeSubtitle),
                    value: settingsState.showWorkAppDotOnHome,
                    onChanged:
                        settingsState.hidePersonalWhenWorkActive ||
                            !settingsState.showWorkAppDot
                        ? null
                        : settingsState.setShowWorkAppDotOnHome,
                  ),
                ],
                _SectionHeader(title: l10n.sectionAI),
                _ApiKeyListTile(
                  apiKey: settingsState.aiApiKey,
                  onChanged: settingsState.setAiApiKey,
                ),
                _SearchApiKeyListTile(
                  apiKey: settingsState.aiSearchApiKey,
                  onChanged: settingsState.setAiSearchApiKey,
                ),
                _AiModelListTile(
                  model: settingsState.aiModel,
                  onChanged: settingsState.setAiModel,
                ),
                _SectionHeader(title: l10n.sectionSupport),
                if (_store == 'playstore')
                  ListTile(
                    leading: const Icon(Icons.star_outline),
                    title: Text(l10n.rateApp),
                    subtitle: Text(l10n.rateAppSubtitle),
                    onTap: () => launchUrl(
                      Uri.parse(
                        'https://play.google.com/store/apps/details?id=nl.bw20.last_launcher',
                      ),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                if (_store == 'fdroid')
                  ListTile(
                    leading: const Icon(Icons.favorite_outline),
                    title: Text(l10n.donate),
                    subtitle: Text(l10n.donateSubtitle),
                    onTap: () => launchUrl(
                      Uri.parse('https://liberapay.com/BW20'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l10n.sendFeedback),
                  subtitle: Text(l10n.sendFeedbackSubtitle),
                  onTap: _launchFeedback,
                ),
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: Text(l10n.help),
                  subtitle: Text(l10n.helpSubtitle),
                  onTap: () => launchUrl(
                    Uri.parse('https://codeberg.org/BW20/last-launcher'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                _SectionHeader(title: l10n.sectionAbout),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.sectionAbout),
                  subtitle: Text(l10n.aboutSubtitle),
                  onTap: () {
                    Navigator.of(context).push(
                      PageRouteBuilder<void>(
                        pageBuilder: (_, __, ___) => const AboutScreen(),
                        transitionDuration: Duration.zero,
                        reverseTransitionDuration: Duration.zero,
                      ),
                    );
                  },
                ),
                SizedBox(height: MediaQuery.of(context).viewPadding.bottom + 8),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _launchFeedback() async {
    final info = await PackageInfo.fromPlatform();
    final subject = Uri.encodeComponent(
      'Last Launcher feedback (v${info.version})',
    );
    await launchUrl(
      Uri.parse('mailto:jorrit@bw20.nl?subject=$subject'),
      mode: LaunchMode.externalApplication,
    );
  }
}

class _ThemeListTile extends StatelessWidget {
  const _ThemeListTile({required this.themeValue, required this.onChanged});

  final String themeValue;
  final ValueChanged<String> onChanged;

  static const _options = ['system', 'light', 'dark', 'extra'];

  static String _label(BuildContext context, String value) {
    final l10n = AppLocalizations.of(context)!;
    return switch (value) {
      'system' => l10n.themeSystem,
      'light' => l10n.themeLight,
      'dark' => l10n.themeDark,
      'extra' => l10n.themeExtra,
      _ => l10n.themeSystem,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: Text(AppLocalizations.of(context)!.themeTitle),
      subtitle: Text(_label(context, themeValue)),
      onTap: () async {
        final result = await showDialog<String>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(AppLocalizations.of(context)!.themeTitle),
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in _options)
                    RadioListTile<String>(
                      groupValue: themeValue,
                      value: option,
                      onChanged: (value) => Navigator.pop(context, value),
                      title: Text(_label(context, option)),
                    ),
                ],
              ),
            ],
          ),
        );
        if (result != null) onChanged(result);
      },
    );
  }
}

/// Converts a [Color] to its uppercase 6-digit RGB hex string (no `#`,
/// alpha ignored — background colors are always fully opaque).
String _colorToHex(Color color) {
  final r = color.red.toRadixString(16).padLeft(2, '0');
  final g = color.green.toRadixString(16).padLeft(2, '0');
  final b = color.blue.toRadixString(16).padLeft(2, '0');
  return '$r$g$b'.toUpperCase();
}

class _BackgroundColorListTile extends StatelessWidget {
  const _BackgroundColorListTile({
    required this.color,
    required this.onChanged,
  });

  final Color color;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.format_paint_outlined),
      // TODO(l10n): replace with a proper AppLocalizations entry, e.g.
      // l10n.backgroundColor / l10n.backgroundColorSubtitle.
      title: const Text('Background color'),
      subtitle: Text('#${_colorToHex(color)}'),
      trailing: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
      ),
      onTap: () async {
        final result = await showDialog<Color>(
          context: context,
          builder: (context) => _BackgroundColorPickerDialog(
            initialColor: color,
          ),
        );
        if (result != null) onChanged(result);
      },
    );
  }
}

/// A dependency-free color picker: preset swatches, RGB sliders, and a hex
/// input, all kept in sync with each other.
class _BackgroundColorPickerDialog extends StatefulWidget {
  const _BackgroundColorPickerDialog({required this.initialColor});

  final Color initialColor;

  @override
  State<_BackgroundColorPickerDialog> createState() =>
      _BackgroundColorPickerDialogState();
}

class _BackgroundColorPickerDialogState
    extends State<_BackgroundColorPickerDialog> {
  static const _presets = <Color>[
    Color(0xFFE6E6FA), // Lavender (default)
    Color(0xFFFFFFFF), // White
    Color(0xFF000000), // Black
    Color(0xFF1A1A1A), // Charcoal
    Color(0xFFD0F0E0), // Mint
    Color(0xFFD0E8FF), // Sky
    Color(0xFFFADCE3), // Rose
    Color(0xFFF0E6D2), // Sand
  ];

  late int _r;
  late int _g;
  late int _b;
  late final TextEditingController _hexController;

  static int _channel(double component) =>
      (component * 255).round().clamp(0, 255);

  Color get _current => Color.fromARGB(255, _r, _g, _b);

  String get _hex =>
      '${_r.toRadixString(16).padLeft(2, '0')}'
      '${_g.toRadixString(16).padLeft(2, '0')}'
      '${_b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();

  @override
  void initState() {
    super.initState();
    _r = widget.initialColor.red;
    _g = widget.initialColor.green;
    _b = widget.initialColor.blue;
    _hexController = TextEditingController(text: _hex);
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _applyColor(Color color) {
    setState(() {
      _r = color.red;
      _g = color.green;
      _b = color.blue;
      _hexController.text = _hex;
    });
  }

  void _applyChannel({int? r, int? g, int? b}) {
    setState(() {
      if (r != null) _r = r;
      if (g != null) _g = g;
      if (b != null) _b = b;
      _hexController.text = _hex;
    });
  }

  void _applyHex(String value) {
    final cleaned = value.replaceAll('#', '').trim();
    if (cleaned.length != 6) return;
    final parsed = int.tryParse(cleaned, radix: 16);
    if (parsed == null) return;
    setState(() {
      _r = (parsed >> 16) & 0xFF;
      _g = (parsed >> 8) & 0xFF;
      _b = parsed & 0xFF;
    });
  }

  Widget _slider(String label, int value, ValueChanged<int> onChanged) {
    return Row(
      children: [
        SizedBox(width: 14, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 255,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(width: 30, child: Text('$value', textAlign: TextAlign.end)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final outline = Theme.of(context).colorScheme.outline;
    return AlertDialog(
      // TODO(l10n): replace with a proper AppLocalizations entry.
      title: const Text('Background color'),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: _current,
                  border: Border.all(color: outline),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final preset in _presets)
                    GestureDetector(
                      onTap: () => _applyColor(preset),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: preset,
                          border: Border.all(
                            color: preset.value == _current.value
                                ? Theme.of(context).colorScheme.primary
                                : outline,
                            width: preset.value == _current.value
                                ? 2
                                : 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _slider('R', _r, (v) => _applyChannel(r: v)),
              _slider('G', _g, (v) => _applyChannel(g: v)),
              _slider('B', _b, (v) => _applyChannel(b: v)),
              const SizedBox(height: 8),
              TextField(
                controller: _hexController,
                decoration: const InputDecoration(
                  prefixText: '#',
                  // TODO(l10n): replace with a proper AppLocalizations entry.
                  labelText: 'Hex',
                ),
                maxLength: 6,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                ],
                onChanged: _applyHex,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.renameDialogCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_current),
          // TODO(l10n): replace with a proper AppLocalizations entry
          // (e.g. l10n.actionSelect / l10n.actionSave).
          child: const Text('Select'),
        ),
      ],
    );
  }
}

class _PanelListTile extends StatelessWidget {
  const _PanelListTile({
    required this.title,
    required this.current,
    required this.onChanged,
  });

  final String title;
  final LauncherModule current;
  final ValueChanged<LauncherModule> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(current.displayName(context)),
      onTap: () async {
        final result = await showDialog<LauncherModule>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(title),
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in launcherModules)
                    RadioListTile<String>(
                      groupValue: current.id,
                      value: option.id,
                      onChanged: (id) => Navigator.pop(
                        context,
                        launcherModules.firstWhere((m) => m.id == id),
                      ),
                      title: Text(option.displayName(context)),
                    ),
                ],
              ),
            ],
          ),
        );
        if (result != null) onChanged(result);
      },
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

/// ListTile for entering the NVIDIA API key. Opens a dialog with a text field.
class _ApiKeyListTile extends StatelessWidget {
  const _ApiKeyListTile({
    required this.apiKey,
    required this.onChanged,
  });

  final String apiKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasKey = apiKey.isNotEmpty;
    final displayKey = hasKey
        ? '${apiKey.substring(0, 4)}…${apiKey.substring(apiKey.length - 4)}'
        : '';
    return ListTile(
      leading: const Icon(Icons.key),
      title: Text(l10n.aiApiKey),
      subtitle: Text(hasKey ? l10n.aiApiKeySubtitle : l10n.aiNoKey),
      trailing: Text(
        displayKey,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withAlpha(100),
          fontFamily: 'JetBrainsMono',
        ),
      ),
      onTap: () async {
        final controller = TextEditingController(text: apiKey);
        final result = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.aiApiKey),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'nvapi-...',
                    helperText: hasKey
                        ? 'Enter a new key to replace the current one.'
                        : 'Get your key at build.nvidia.com/settings/api-keys',
                  ),
                  maxLines: 1,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.renameDialogCancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: Text(l10n.renameDialogSave),
              ),
            ],
          ),
        );
        if (result != null && result.isNotEmpty) {
          onChanged(result);
        }
      },
    );
  }
}

/// ListTile for entering an optional Tavily or Brave web search API key.
class _SearchApiKeyListTile extends StatelessWidget {
  const _SearchApiKeyListTile({
    required this.apiKey,
    required this.onChanged,
  });

  final String apiKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasKey = apiKey.isNotEmpty;
    final provider = apiKey.startsWith('tvly-') ? 'Tavily' : 'Brave Search';
    final displayKey = hasKey && apiKey.length >= 8
        ? '${apiKey.substring(0, 4)}…${apiKey.substring(apiKey.length - 4)}'
        : '';
    return ListTile(
      leading: const Icon(Icons.public),
      title: const Text('Web search API key (optional)'),
      subtitle: Text(
        hasKey
            ? 'Using $provider for web search'
            : 'Using DuckDuckGo (no key needed)',
      ),
      trailing: hasKey
          ? Text(
              displayKey,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color:
                        Theme.of(context).colorScheme.onSurface.withAlpha(100),
                    fontFamily: 'JetBrainsMono',
                  ),
            )
          : null,
      onTap: () async {
        final controller = TextEditingController(text: apiKey);
        final result = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Web search API key'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: 'tvly-... or Brave key (leave empty for DDG)',
                    helperText:
                        'Optional: Tavily (tvly-...) or Brave Search API key. '
                        'Leave empty to use DuckDuckGo.',
                  ),
                  maxLines: 1,
                ),
              ],
            ),
            actions: [
              if (hasKey)
                TextButton(
                  onPressed: () => Navigator.pop(context, ''),
                  child: const Text('Clear'),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.renameDialogCancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: Text(l10n.renameDialogSave),
              ),
            ],
          ),
        );
        if (result != null) {
          onChanged(result);
        }
      },
    );
  }
}

/// ListTile for picking the Nemotron model. Opens a radio dialog.
class _AiModelListTile extends StatelessWidget {
  const _AiModelListTile({
    required this.model,
    required this.onChanged,
  });

  final String model;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(Icons.model_training),
      title: Text(l10n.aiModel),
      subtitle: Text(aiModelLabel(model)),
      onTap: () async {
        final result = await showDialog<String>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(l10n.aiModel),
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final option in kAiModels)
                    RadioListTile<String>(
                      groupValue: model,
                      value: option.id,
                      onChanged: (value) => Navigator.pop(context, value),
                      title: Text(option.label),
                    ),
                ],
              ),
            ],
          ),
        );
        if (result != null) onChanged(result);
      },
    );
  }
}
