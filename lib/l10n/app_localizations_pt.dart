import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Last Launcher';

  @override
  String get appTagline => 'O último launcher de que vais precisar';

  @override
  String get settings => 'Definições';

  @override
  String get sectionAppearance => 'Aparência';

  @override
  String get sectionHome => 'Ecrã inicial';

  @override
  String get sectionAppDrawer => 'Gaveta de aplicações';

  @override
  String get sectionTasks => 'Tarefas';

  @override
  String get sectionModules => 'Módulos';

  @override
  String get sectionSupport => 'Apoio';

  @override
  String get sectionAbout => 'Acerca';

  @override
  String get sectionSearch => 'Pesquisa';

  @override
  String get sectionWork => 'Perfil de trabalho';

  @override
  String get sectionAI => 'AI assistant';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeExtra => 'Extra';

  @override
  String get hideStatusBar => 'Ecrã inteiro';

  @override
  String get hideStatusBarSubtitle => 'Ocultar barra de estado e de navegação';

  @override
  String get showHints => 'Mostrar dicas';

  @override
  String get showHintsSubtitle => 'Mostrar dicas de utilização em toda a aplicação';

  @override
  String get hidePinnedApps => 'Ocultar aplicações fixadas';

  @override
  String get hidePinnedAppsSubtitle => 'Ocultar aplicações fixadas da gaveta';

  @override
  String get includeHiddenInSearch => 'Incluir ocultas na pesquisa';

  @override
  String get includeHiddenInSearchSubtitle => 'Permite que a pesquisa encontre aplicações ocultas';

  @override
  String get matchOriginalName => 'Corresponder nome original';

  @override
  String get matchOriginalNameSubtitle => 'Encontrar aplicações renomeadas pelo nome original';

  @override
  String get hiddenApps => 'Aplicações ocultas';

  @override
  String get hiddenAppsNone => 'Nenhuma';

  @override
  String hiddenAppsCount(int count) {
    return '$count ocultas';
  }

  @override
  String get noHiddenApps => 'Nenhuma aplicação oculta';

  @override
  String get leftOfHome => 'Módulo esquerdo';

  @override
  String get rightOfHome => 'Módulo direito';

  @override
  String get panelNone => 'Nenhum';

  @override
  String get lockLayout => 'Bloquear disposição';

  @override
  String get lockLayoutSubtitle => 'Desativar fixar e o toque longo no ecrã inicial';

  @override
  String get doubleTapToSleep => 'Toque duplo para suspender';

  @override
  String get doubleTapToSleepSubtitle => 'Requer serviço de acessibilidade ativado nas configurações do sistema';

  @override
  String get doubleTapToSleepDialogTitle => 'Turn on accessibility service';

  @override
  String get doubleTapToSleepDialog => 'This uses the AccessibilityService API to lock the screen when you double-tap. It does nothing else. You will be redirected to system settings to turn it on.';

  @override
  String get doubleTapToSleepPrivacy => 'We do not collect, store, or share any personal or sensitive user data through the AccessibilityService API.';

  @override
  String get setAsDefault => 'Definir como app inicial predefinida';

  @override
  String get setAsDefaultSubtitle => 'Abrir o seletor do sistema';

  @override
  String get searchOnlyMode => 'Apenas pesquisa';

  @override
  String get searchOnlyModeSubtitle => 'Ocultar nomes das aplicações, pesquisar para abrir';

  @override
  String get autoShowKeyboard => 'Mostrar teclado';

  @override
  String get autoShowKeyboardAppsSubtitle => 'Abrir o teclado ao abrir a gaveta';

  @override
  String get autoShowKeyboardTasksSubtitle => 'Abrir o teclado ao abrir as tarefas';

  @override
  String get autoLaunchOnMatch => 'Abrir ao corresponder';

  @override
  String get autoLaunchOnMatchSubtitle => 'Abrir quando apenas uma aplicação corresponder';

  @override
  String get quickLaunchHints => 'Dicas de abertura rápida';

  @override
  String get quickLaunchHintsSubtitle => 'Realçar os caracteres únicos mais curtos para abrir';

  @override
  String get extraChar => 'Extra character';

  @override
  String get extraCharSubtitle => 'Require an extra character before auto-launch';

  @override
  String get panelTasks => 'tarefas';

  @override
  String get panelAI => 'AI assistant';

  @override
  String get removeOnComplete => 'Remover ao concluir';

  @override
  String get removeOnCompleteSubtitle => 'Remover tarefas quando marcadas como concluídas';

  @override
  String get clearCompletedDaily => 'Limpar concluídas diariamente';

  @override
  String get clearCompletedDailySubtitle => 'Remover tarefas concluídas no fim do dia';

  @override
  String get donate => 'Doar';

  @override
  String get donateSubtitle => 'Apoia o desenvolvimento do Last Launcher';

  @override
  String get rateApp => 'Avaliar Last Launcher';

  @override
  String get rateAppSubtitle => 'Deixa uma avaliação na Play Store';

  @override
  String get sendFeedback => 'Enviar comentários';

  @override
  String get sendFeedbackSubtitle => 'Envia um e-mail ao programador';

  @override
  String get help => 'Ajuda';

  @override
  String get helpSubtitle => 'Ver a página do projeto';

  @override
  String get version => 'Versão';

  @override
  String get license => 'Licença';

  @override
  String get openSourceLicenses => 'Licenças de código aberto';

  @override
  String get aboutSubtitle => 'Versão e licenças';

  @override
  String get hintSwipeUp => 'Desliza para cima para apps';

  @override
  String hintSwipeRightFor(String module) {
    return 'Desliza à direita para $module';
  }

  @override
  String hintSwipeLeftFor(String module) {
    return 'Desliza à esquerda para $module';
  }

  @override
  String get hintLongPress => 'Prime longamente para as definições';

  @override
  String get noResults => 'Sem resultados';

  @override
  String get emptyTaskList => 'Escreve para adicionar uma tarefa';

  @override
  String get returnToAddTask => 'Prime Enter para adicionar uma tarefa';

  @override
  String get actionRename => 'Renomear';

  @override
  String get actionUnpin => 'Desafixar';

  @override
  String get actionPin => 'Fixar';

  @override
  String get actionPinFull => 'Cheio';

  @override
  String get actionHide => 'Ocultar';

  @override
  String get actionUnhide => 'Mostrar';

  @override
  String get actionRemove => 'Remover';

  @override
  String get actionClose => 'Fechar';

  @override
  String get actionAppInfo => 'Informações da aplicação';

  @override
  String get actionEnable => 'Ativar';

  @override
  String get renameDialogTitle => 'Renomear';

  @override
  String get renameDialogCancel => 'Cancelar';

  @override
  String get renameDialogSave => 'Guardar';

  @override
  String get showWorkAppDot => 'Ponto do perfil de trabalho';

  @override
  String get showWorkAppDotSubtitle => 'Mostrar um pequeno ponto antes dos apps do perfil de trabalho';

  @override
  String get showWorkAppDotOnHome => 'Mostrar ponto no ecrã inicial';

  @override
  String get showWorkAppDotOnHomeSubtitle => 'Mostrar ponto do perfil de trabalho nas apps fixadas do ecrã inicial';

  @override
  String get hidePersonalWhenWorkActive => 'Não mostrar apps pessoais';

  @override
  String get hidePersonalWhenWorkActiveSubtitle => 'As apps pessoais reaparecem quando o perfil de trabalho é pausado';

  @override
  String get homeScreenFull => 'O ecrã inicial está cheio';

  @override
  String get sectionObsidianSync => 'Sincronização Obsidian';

  @override
  String get obsidianSyncEnabled => 'Sincronizar com o cofre Obsidian';

  @override
  String get obsidianSyncEnabledSubtitle => 'Ler/escrever tasks.md no seu cofre local Obsidian';

  @override
  String get obsidianVaultFolder => 'Pasta do cofre';

  @override
  String get obsidianVaultFolderNotSelected => 'Não selecionado';

  @override
  String get syncToVault => 'Enviar para o cofre';

  @override
  String get syncFromVault => 'Baixar do cofre';

  @override
  String get syncSuccess => 'Sincronizado';

  @override
  String syncError(String error) {
    return 'Erro de sincronização: $error';
  }

  @override
  String get noFolderSelected => 'Nenhuma pasta do cofre selecionada';

  @override
  String get obsidianVaultFolderPermission => 'All files access';

  @override
  String get obsidianVaultFolderPermissionSubtitle => 'Grant access to read/write files outside the app';

  @override
  String get obsidianVaultFolderHint => '/storage/emulated/0/Documents/Obsidian';

  @override
  String get obsidianVaultFolderSave => 'Save';

  @override
  String get sectionBackup => 'Cópia de segurança';

  @override
  String get backupSettings => 'Fazer backup das definições';

  @override
  String get backupSettingsSubtitle => 'Guardar aplicações fixas, tarefas e definições no cofre';

  @override
  String get backupSuccess => 'Cópia de segurança guardada';

  @override
  String get backupFailed => 'Cópia de segurança falhada';

  @override
  String get restoreSettings => 'Restaurar definições';

  @override
  String get restoreSettingsSubtitle => 'Restaurar aplicações fixas, tarefas e definições a partir do cofre';

  @override
  String get restoreSettingsConfirm => 'Isto vai substituir as suas definições actuais, aplicações fixas e tarefas. Continuar?';

  @override
  String get restoreSuccess => 'Definições restauradas';

  @override
  String get noBackupFound => 'Nenhuma cópia de segurança encontrada no cofre';

  @override
  String get aiAssistant => 'Assistant';

  @override
  String get aiNoKey => 'No AI API key configured';

  @override
  String get aiNoKeySubtitle => 'Enter your NVIDIA API key in settings to start chatting.';

  @override
  String get aiThinking => 'Thinking...';

  @override
  String get actionSend => 'Send';

  @override
  String get actionClear => 'Clear';

  @override
  String get aiApiKey => 'NVIDIA API key';

  @override
  String get aiApiKeySubtitle => 'Your build.nvidia.com API key (nvapi-...)';

  @override
  String get aiModel => 'Nemotron model';

  @override
  String get aiModelSubtitle => 'Model used for chat completions';

  @override
  String get aiYou => 'You';

  @override
  String get aiConversations => 'Conversations';

  @override
  String get aiNewConversation => 'New conversation';

  @override
  String get aiNoConversations => 'No conversations yet';
}
