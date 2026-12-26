import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:last_launcher/features/modules/calendar/calendar_state.dart';
import 'package:last_launcher/features/modules/tasks/task_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:last_launcher/shared/data/ai_models.dart';
import 'package:last_launcher/shared/data/ai_service.dart';
import 'package:last_launcher/shared/data/web_search_service.dart';

/// File name for storing conversations in the Obsidian vault.
const _aiVaultFileName = 'AI Conversations.json';

/// Default system prompt prepended to every conversation.
const _systemPrompt = AIMessage(
  role: 'system',
  content: kDefaultSystemPrompt,
);

/// A saved conversation in the vault.
class AIConversation {
  const AIConversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  final String title;
  final String createdAt;
  final String updatedAt;
  final List<AIMessage> messages;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'messages': messages.map((m) => m.toJson()).toList(),
    };
  }

  factory AIConversation.fromJson(Map<String, dynamic> json) {
    return AIConversation(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
      messages: (json['messages'] as List<dynamic>)
          .map((e) {
            final map = e as Map<String, dynamic>;
            return AIMessage(
              role: map['role'] as String,
              content: map['content'] as String,
            );
          })
          .toList(),
    );
  }
}

/// Conversation state for the AI assistant panel.
///
/// Manages multiple conversations, streams responses from the Nemotron API,
/// and persists conversation history to the Obsidian vault.
class AIState extends ChangeNotifier {
  AIState({
    required this.settingsState,
    required this.appChannel,
    required this.taskState,
    required this.calendarState,
  }) : _service = AiService(apiKey: settingsState.aiApiKey) {
    _load();
  }

  final SettingsState settingsState;
  final AppChannel appChannel;
  final TaskState taskState;
  final CalendarState calendarState;
  final AiService _service;
  final WebSearchService _searchService = WebSearchService();

  List<AIConversation> _conversations = [];
  String? _currentConversationId;
  List<AIMessage> _messages = [];
  bool _loading = false;
  bool _searching = false;
  bool _stopRequested = false;
  String? _statusMessage;
  String _reasoningText = '';
  String? _error;

  List<AIConversation> get conversations => List.unmodifiable(_conversations);
  String? get currentConversationId => _currentConversationId;
  List<AIMessage> get messages => List.unmodifiable(_messages);
  bool get loading => _loading;
  bool get searching => _searching;
  String? get statusMessage => _statusMessage;
  String get reasoningText => _reasoningText;
  String? get error => _error;
  bool get hasApiKey => settingsState.aiApiKey.isNotEmpty;
  bool get canRetry => !_loading && _messages.any((m) => m.role == 'user');

  /// Requests cancellation of the currently running generation/tool loop.
  void stopGeneration() {
    if (!_loading) return;
    _stopRequested = true;
    _setLoading(false);
  }

  AIConversation? get currentConversation {
    if (_currentConversationId == null) return null;
    return _conversations.firstWhere(
      (c) => c.id == _currentConversationId,
      orElse: () => _conversations.isNotEmpty ? _conversations.first : throw StateError('No conversations'),
    );
  }

  void _setLoading(bool value) {
    _loading = value;
    if (!value) {
      _searching = false;
      _statusMessage = null;
    }
    notifyListeners();
  }

  void _setSearching(bool value, {String? status}) {
    _searching = value;
    _statusMessage = status;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void _load() {
    _service.setApiKey(settingsState.aiApiKey);
    _loadFromVault().then((_) {
      if (_conversations.isEmpty) {
        _createNewConversation(inMemoryOnly: true);
      }
    });
  }

  /// Loads conversations from the Obsidian vault.
  Future<void> _loadFromVault() async {
    final uri = settingsState.obsidianVaultUri;
    if (uri.isEmpty) return;
    try {
      final content = await appChannel.readVaultFile(
        folderPath: uri,
        fileName: _aiVaultFileName,
      );
      if (content == null || content.isEmpty) return;
      final List<dynamic> list = jsonDecode(content) as List<dynamic>;
      _conversations = list
          .map((e) => AIConversation.fromJson(e as Map<String, dynamic>))
          .toList();
      // If there are conversations, load the most recent one.
      if (_conversations.isNotEmpty) {
        _conversations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        _currentConversationId = _conversations.first.id;
        _messages = List.from(_conversations.first.messages);
      } else {
        _createNewConversation(inMemoryOnly: true);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load AI conversations from vault: $e');
      _createNewConversation(inMemoryOnly: true);
    }
  }

  /// Creates a new conversation. If [inMemoryOnly] is true, it won't be saved
  /// to the vault yet (used when no vault is configured or on first load).
  void _createNewConversation({bool inMemoryOnly = false}) {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final now = DateTime.now().toIso8601String();
    final conversation = AIConversation(
      id: id,
      title: 'New Conversation',
      createdAt: now,
      updatedAt: now,
      messages: [_systemPrompt],
    );
    _conversations.insert(0, conversation);
    _currentConversationId = id;
    _messages = [_systemPrompt];
    if (!inMemoryOnly) {
      _saveToVault();
    }
    notifyListeners();
  }

  /// Saves all conversations to the Obsidian vault.
  Future<void> _saveToVault() async {
    final uri = settingsState.obsidianVaultUri;
    if (uri.isEmpty) return;
    try {
      final content = jsonEncode(
        _conversations.map((c) => c.toJson()).toList(),
      );
      await appChannel.writeVaultFile(
        folderPath: uri,
        content: content,
        fileName: _aiVaultFileName,
      );
    } catch (e) {
      debugPrint('Failed to save AI conversations to vault: $e');
    }
  }

  /// Switches to an existing conversation by id.
  Future<void> selectConversation(String conversationId) async {
    final conversation = _conversations.firstWhere(
      (c) => c.id == conversationId,
      orElse: () => throw Exception('Conversation not found'),
    );
    _currentConversationId = conversationId;
    _messages = List.from(conversation.messages);
    notifyListeners();
  }

  /// Creates a new empty conversation and switches to it.
  Future<void> newConversation() async {
    _createNewConversation();
  }

  /// Renames a conversation by id and persists to the vault.
  Future<void> renameConversation(String conversationId, String newTitle) async {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;
    final index = _conversations.indexWhere((c) => c.id == conversationId);
    if (index == -1) return;
    _conversations[index] = AIConversation(
      id: _conversations[index].id,
      title: trimmed,
      createdAt: _conversations[index].createdAt,
      updatedAt: _conversations[index].updatedAt,
      messages: _conversations[index].messages,
    );
    notifyListeners();
    await _saveToVault();
  }

  /// Deletes a conversation by id.
  Future<void> deleteConversation(String conversationId) async {
    _conversations.removeWhere((c) => c.id == conversationId);
    if (_currentConversationId == conversationId) {
      if (_conversations.isNotEmpty) {
        await selectConversation(_conversations.first.id);
      } else {
        await newConversation();
      }
    }
    await _saveToVault();
  }

  /// Retries the last user message after an error without duplicating it.
  Future<void> retryLastMessage() async {
    if (_loading) return;
    final lastUserIndex = _messages.lastIndexWhere((m) => m.role == 'user');
    if (lastUserIndex == -1) return;
    final lastUserText = _messages[lastUserIndex].content;
    _messages.removeRange(lastUserIndex, _messages.length);
    await sendMessage(lastUserText);
  }

  /// Sends a user message and streams the assistant response.
  Future<void> sendMessage(String text) async {
    if (!hasApiKey) {
      _setError('No API key configured. Set one in settings.');
      return;
    }
    if (text.trim().isEmpty) return;

    _stopRequested = false;
    _reasoningText = '';
    _statusMessage = null;
    _setError(null);
    _setLoading(true);

    // Ensure there's always a current conversation (e.g. if vault URI was
    // set after the state was created).
    if (_currentConversationId == null) {
      _createNewConversation(inMemoryOnly: true);
    }

    try {
      _service.setApiKey(settingsState.aiApiKey);

      // Append user message.
      final userMsg = AIMessage(role: 'user', content: text.trim());
      _messages.add(userMsg);
      notifyListeners();

      final supportsReasoning =
          aiModelSupportsReasoningEffort(settingsState.aiModel);
      final reasoningEffort = supportsReasoning &&
              settingsState.aiReasoningEffort != 'none'
          ? settingsState.aiReasoningEffort
          : null;

      final now = DateTime.now();
      final todayStr = CalendarState.formatDate(now);
      final runtimeSystemPrompt = AIMessage(
        role: 'system',
        content:
            '$kDefaultSystemPrompt\nCurrent local date/time: $todayStr ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}.',
      );
      final requestMessages = <AIMessage>[
        runtimeSystemPrompt,
        ..._messages.where((m) => m.role != 'system'),
      ];
      final buffer = StringBuffer();
      final reasoningBuffer = StringBuffer();
      var useTools = true;
      var pendingToolResults = false;

      void handleDelta(String delta) {
        if (_stopRequested) return;
        buffer.write(delta);
        if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
          _messages.last = AIMessage(
            role: 'assistant',
            content: buffer.toString(),
          );
        } else {
          _messages.add(
            AIMessage(role: 'assistant', content: buffer.toString()),
          );
        }
        notifyListeners();
      }

      void handleReasoning(String delta) {
        if (_stopRequested) return;
        reasoningBuffer.write(delta);
        _reasoningText = reasoningBuffer.toString();
        notifyListeners();
      }

      for (var round = 0; round < 10; round++) {
        final request = AICompletionRequest(
          model: settingsState.aiModel,
          messages: requestMessages,
          stream: true,
          reasoningEffort: reasoningEffort,
          tools: useTools ? kAllAiTools : null,
        );

        AIStreamResult result;
        try {
          result = await _service.completeStream(
            request: request,
            onDelta: handleDelta,
            onReasoningDelta: handleReasoning,
          );
        } on AiException catch (e) {
          // Some models reject the `tools` parameter with HTTP 400; retry once
          // without tools so they still work.
          if (useTools && e.statusCode == 400) {
            useTools = false;
            round--;
            continue;
          }
          rethrow;
        }

        if (_stopRequested || result.toolCalls.isEmpty) {
          pendingToolResults = false;
          break;
        }

        // Remove any partial preamble streamed before tool calls and reset
        // buffer for the final answer.
        if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
          _messages.removeLast();
        }
        buffer.clear();

        requestMessages.add(
          AIMessage(
            role: 'assistant',
            content: result.content,
            toolCalls: result.toolCalls,
          ),
        );

        pendingToolResults = true;
        try {
          for (final toolCall in result.toolCalls) {
            if (_stopRequested) break;
            _setSearching(true, status: _describeToolCall(toolCall));
            final toolOutput = await _executeToolCall(toolCall);
            requestMessages.add(
              AIMessage(
                role: 'tool',
                toolCallId: toolCall.id,
                content: toolOutput,
              ),
            );
          }
        } finally {
          _setSearching(false);
        }
        if (_stopRequested) break;
      }

      // If we hit the round limit while tool results are still pending and no
      // final answer was streamed, force one final summary call without tools.
      if (!_stopRequested && pendingToolResults && buffer.isEmpty) {
        _setSearching(true, status: 'Summarizing results...');
        try {
          await _service.completeStream(
            request: AICompletionRequest(
              model: settingsState.aiModel,
              messages: requestMessages,
              stream: true,
              reasoningEffort: reasoningEffort,
            ),
            onDelta: handleDelta,
            onReasoningDelta: handleReasoning,
          );
        } finally {
          _setSearching(false);
        }
      }

      // Ensure the final assistant message is saved.
      if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
        _messages.last = AIMessage(
          role: 'assistant',
          content: buffer.toString(),
        );
      } else if (buffer.isNotEmpty) {
        _messages.add(
          AIMessage(role: 'assistant', content: buffer.toString()),
        );
      }

      // Update the current conversation in the list.
      _updateCurrentConversation();
      await _saveToVault();
    } on AiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Failed to get response: $e');
    } finally {
      _setLoading(false);
    }
  }

  String _describeToolCall(AIToolCall toolCall) {
    Map<String, dynamic> args = const {};
    if (toolCall.arguments.trim().isNotEmpty) {
      try {
        args = jsonDecode(toolCall.arguments) as Map<String, dynamic>;
      } catch (_) {}
    }
    return switch (toolCall.name) {
      'web_search' => 'Searching web: "${args['query'] ?? ''}"',
      'fetch_webpage' => 'Reading page: ${args['url'] ?? ''}',
      'list_tasks' => 'Checking tasks...',
      'add_task' => 'Adding task: "${args['title'] ?? ''}"',
      'add_subtask' => 'Adding sub-task: "${args['title'] ?? ''}"',
      'remove_task' => 'Removing task: "${args['task_id_or_title'] ?? ''}"',
      'toggle_task' => 'Updating task: "${args['task_id_or_title'] ?? ''}"',
      'list_calendar_events' => 'Checking calendar...',
      'add_calendar_event' => 'Adding event: "${args['title'] ?? ''}"',
      'update_calendar_event' => 'Updating event: "${args['id_or_title'] ?? ''}"',
      'remove_calendar_event' => 'Removing event: "${args['id_or_title'] ?? ''}"',
      'list_vault_files' => 'Listing vault files...',
      'read_vault_file' => 'Reading note: ${args['path'] ?? ''}',
      'write_vault_file' => 'Writing note: ${args['path'] ?? ''}',
      _ => 'Running ${toolCall.name}...',
    };
  }

  Future<String> _executeToolCall(AIToolCall toolCall) async {
    Map<String, dynamic> args = const {};
    if (toolCall.arguments.trim().isNotEmpty) {
      try {
        args = jsonDecode(toolCall.arguments) as Map<String, dynamic>;
      } catch (_) {}
    }

    switch (toolCall.name) {
      case 'web_search':
        final query = args['query'] as String? ?? toolCall.arguments;
        return _searchService.search(
          query,
          apiKey: settingsState.aiSearchApiKey,
        );
      case 'fetch_webpage':
        final url = args['url'] as String? ?? toolCall.arguments;
        return _searchService.fetchWebpage(url);
      case 'list_tasks':
        if (taskState.tasks.isEmpty) return 'No tasks.';
        return jsonEncode(taskState.tasks.map((t) => t.toJson()).toList());
      case 'add_task':
        final title = (args['title'] as String? ?? '').trim();
        if (title.isEmpty) return 'Task title cannot be empty.';
        final rawSubs = args['sub_tasks'] as List<dynamic>? ?? const [];
        final subs = rawSubs.map((e) => e.toString()).toList();
        final eventId = args['event_id'] as String?;
        final dueDate = args['due_date'] as String?;
        final task = await taskState.addTask(
          title,
          subTaskTitles: subs,
          eventId: eventId,
          dueDate: dueDate,
        );
        return 'Added task "${task.title}" (id: ${task.id})'
            '${task.subTasks.isNotEmpty ? ' with ${task.subTasks.length} sub-task(s)' : ''}'
            '${task.eventId != null ? ' linked to event ${task.eventId}' : ''}'
            '${task.dueDate != null ? ' due ${task.dueDate}' : ''}.';
      case 'add_subtask':
        final ref = (args['task_id_or_title'] as String? ?? '').trim();
        final title = (args['title'] as String? ?? '').trim();
        final parent = taskState.findTask(ref);
        if (parent == null) return 'Task "$ref" not found.';
        final added = await taskState.addSubTask(parent.id, title);
        return added
            ? 'Added sub-task "$title" to "${parent.title}".'
            : 'Could not add sub-task.';
      case 'remove_task':
        final ref = (args['task_id_or_title'] as String? ?? '').trim();
        final target = taskState.findTask(ref);
        if (target == null) return 'Task "$ref" not found.';
        await taskState.removeTask(target.id);
        return 'Removed task "${target.title}".';
      case 'toggle_task':
        final ref = (args['task_id_or_title'] as String? ?? '').trim();
        final target = taskState.findTask(ref);
        if (target == null) return 'Task "$ref" not found.';
        await taskState.toggleTask(target.id);
        return 'Toggled task "${target.title}" (now ${!target.done ? 'done' : 'incomplete'}).';
      case 'list_calendar_events':
        final startDate = args['start_date'] as String?;
        final endDate = args['end_date'] as String?;
        final events = calendarState.eventsInRange(
          startDate: startDate,
          endDate: endDate,
        );
        if (events.isEmpty) return 'No calendar events found.';
        return jsonEncode(events.map((e) => e.toJson()).toList());
      case 'add_calendar_event':
        final title = (args['title'] as String? ?? '').trim();
        final date = (args['date'] as String? ?? '').trim();
        if (title.isEmpty || date.isEmpty) {
          return 'Event title and date (YYYY-MM-DD) are required.';
        }
        final time = args['time'] as String?;
        final rawReminder = args['reminder_minutes'];
        final reminderMinutes = rawReminder is int
            ? rawReminder
            : (rawReminder is num
                ? rawReminder.toInt()
                : (time != null && time.trim().isNotEmpty ? 10 : null));
        final event = await calendarState.addEvent(
          title: title,
          date: date,
          time: time,
          notes: args['notes'] as String?,
          reminderMinutes: reminderMinutes,
        );
        return 'Added calendar event "${event.title}" (id: ${event.id}) on ${event.date}'
            '${event.time != null ? ' at ${event.time}' : ''}'
            '${event.reminderMinutes != null ? ' with ${event.reminderMinutes}m alert' : ''}.';
      case 'update_calendar_event':
        final ref = (args['id_or_title'] as String? ?? '').trim();
        final date = args['date'] as String?;
        final existing = calendarState.findEvent(ref, date: date);
        if (existing == null) return 'Calendar event "$ref" not found.';
        final newDate = args['new_date'] as String?;
        final rawReminder = args['reminder_minutes'];
        final reminderMinutes =
            rawReminder is num ? rawReminder.toInt() : null;
        final updated = await calendarState.updateEvent(
          id: existing.id,
          title: args['new_title'] as String?,
          date: newDate,
          time: args['new_time'] as String?,
          notes: args['new_notes'] as String?,
          reminderMinutes: reminderMinutes,
        );
        if (updated == null) return 'Failed to update event.';
        if (newDate != null && newDate.trim().isNotEmpty) {
          await taskState.updateDueDateForEvent(existing.id, newDate.trim());
        }
        return 'Updated calendar event "${updated.title}" (id: ${updated.id}) to ${updated.date}'
            '${updated.time != null ? ' at ${updated.time}' : ''}.';
      case 'remove_calendar_event':
        final ref = (args['id_or_title'] as String? ?? '').trim();
        final date = args['date'] as String?;
        final removed =
            await calendarState.removeByIdOrTitle(ref, date: date);
        if (removed == null) return 'Calendar event "$ref" not found.';
        final removedTasks = await taskState.removeTasksForEvent(removed.id);
        return 'Removed calendar event "${removed.title}"'
            '${removedTasks > 0 ? ' and $removedTasks linked task(s)' : ''}.';
      case 'list_vault_files':
        final uri = settingsState.obsidianVaultUri;
        if (uri.isEmpty) {
          return 'Obsidian vault is not configured in Settings.';
        }
        final subPath = args['sub_path'] as String?;
        final files = await appChannel.listVaultFiles(
          folderPath: uri,
          subPath: subPath,
        );
        if (files.isEmpty) return 'No files found in Obsidian vault.';
        return jsonEncode(files);
      case 'read_vault_file':
        final uri = settingsState.obsidianVaultUri;
        if (uri.isEmpty) {
          return 'Obsidian vault is not configured in Settings.';
        }
        final path = (args['path'] as String? ?? '').trim();
        if (path.isEmpty) return 'File path is required.';
        final content = await appChannel.readVaultFile(
          folderPath: uri,
          fileName: path,
          useRoot: true,
        );
        if (content == null || content.isEmpty) {
          return 'File "$path" is empty or does not exist.';
        }
        return content.length > 6000
            ? '${content.substring(0, 6000)}…'
            : content;
      case 'write_vault_file':
        final uri = settingsState.obsidianVaultUri;
        if (uri.isEmpty) {
          return 'Obsidian vault is not configured in Settings.';
        }
        final path = (args['path'] as String? ?? '').trim();
        final content = args['content'] as String? ?? '';
        if (path.isEmpty) return 'File path is required.';
        final ok = await appChannel.writeVaultFile(
          folderPath: uri,
          fileName: path,
          content: content,
          useRoot: true,
        );
        return ok
            ? 'Wrote "$path" to Obsidian vault.'
            : 'Failed to write "$path".';
      default:
        return 'Unknown tool: ${toolCall.name}';
    }
  }

  /// Derives a short title from the first user message when [currentTitle]
  /// is still the default placeholder.
  String _resolveTitle(String currentTitle) {
    if (currentTitle != 'New Conversation') return currentTitle;
    for (final msg in _messages) {
      if (msg.role == 'user') {
        final singleLine = msg.content.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (singleLine.isEmpty) continue;
        return singleLine.length > 40
            ? '${singleLine.substring(0, 40)}…'
            : singleLine;
      }
    }
    return currentTitle;
  }

  /// Updates the current conversation entry in [_conversations] with the
  /// latest messages and timestamp.
  void _updateCurrentConversation() {
    if (_currentConversationId == null) return;
    final index = _conversations.indexWhere((c) => c.id == _currentConversationId);
    if (index == -1) return;
    final now = DateTime.now().toIso8601String();
    _conversations[index] = AIConversation(
      id: _conversations[index].id,
      title: _resolveTitle(_conversations[index].title),
      createdAt: _conversations[index].createdAt,
      updatedAt: now,
      messages: List.from(_messages),
    );
    // Move to top of list.
    final conv = _conversations.removeAt(index);
    _conversations.insert(0, conv);
    notifyListeners();
  }

  /// Clears the current conversation history (keeps the system prompt).
  Future<void> clearConversation() async {
    _messages = [_systemPrompt];
    _updateCurrentConversation();
    notifyListeners();
    await _saveToVault();
  }

  @override
  void dispose() {
    _service.dispose();
    _searchService.dispose();
    super.dispose();
  }
}
