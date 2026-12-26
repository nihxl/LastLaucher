// Request/response data classes for the NVIDIA Nemotron chat completions API.
// The API is OpenAI-compatible: POST https://integrate.api.nvidia.com/v1/chat/completions

/// A function tool call returned by the model.
class AIToolCall {
  const AIToolCall({
    required this.id,
    required this.name,
    required this.arguments,
  });

  final String id;
  final String name;
  final String arguments;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': 'function',
      'function': {
        'name': name,
        'arguments': arguments,
      },
    };
  }
}

class AIMessage {
  const AIMessage({
    required this.role,
    required this.content,
    this.toolCalls,
    this.toolCallId,
  });

  /// One of 'system', 'user', 'assistant', or 'tool'.
  final String role;
  final String content;
  final List<AIToolCall>? toolCalls;
  final String? toolCallId;

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'content': toolCalls != null && content.isEmpty ? null : content,
      if (toolCalls != null && toolCalls!.isNotEmpty)
        'tool_calls': toolCalls!.map((t) => t.toJson()).toList(),
      if (toolCallId != null) 'tool_call_id': toolCallId,
    };
  }
}

/// Supported NVIDIA Nemotron models (id -> display label).
const kAiModels = <({String id, String label})>[
  (id: 'nvidia/nemotron-3.5-bolt-e4b', label: 'Nemotron 3.5 Bolt (E4B)'),
  (
    id: 'nvidia/nemotron-3.5-lightning-30b-a3b',
    label: 'Nemotron 3.5 Lightning (30B)',
  ),
  (
    id: 'nvidia/nemotron-3.5-super-vl-120b-a12b',
    label: 'Nemotron 3.5 Super VL (120B)',
  ),
  (id: 'nvidia/nemotron-3-ultra-550b-a55b', label: 'Nemotron 3 Ultra (550B)'),
  (
    id: 'nvidia/nemotron-3-nano-omni-30b-a3b-reasoning',
    label: 'Nemotron 3 Nano Omni (30B)',
  ),
];

/// Returns the human-readable display label for a Nemotron [model] ID.
String aiModelLabel(String model) {
  for (final entry in kAiModels) {
    if (entry.id == model) return entry.label;
  }
  return model;
}

/// Returns whether [model] supports the `reasoning_effort` request parameter.
bool aiModelSupportsReasoningEffort(String model) {
  return switch (model) {
    'nvidia/nemotron-3.5-bolt-e4b' => true,
    'nvidia/nemotron-3.5-super-vl-120b-a12b' => true,
    _ => false,
  };
}

/// OpenAI-compatible `web_search` tool schema.
const kWebSearchTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'web_search',
    'description':
        'Search the web for current, real-time, or up-to-date information '
        'such as weather, news, sports scores, prices, or recent events.',
    'parameters': {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description': 'The web search query.',
        },
      },
      'required': ['query'],
    },
  },
};

/// OpenAI-compatible `fetch_webpage` tool schema.
const kFetchWebpageTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'fetch_webpage',
    'description':
        'Fetch and read the text content of a specific webpage URL (for example '
        'from web_search results) when snippets alone do not have the answer.',
    'parameters': {
      'type': 'object',
      'properties': {
        'url': {
          'type': 'string',
          'description': 'The full http or https URL to read.',
        },
      },
      'required': ['url'],
    },
  },
};

const kListTasksTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'list_tasks',
    'description':
        'List all current tasks and their sub-tasks in the launcher.',
    'parameters': {
      'type': 'object',
      'properties': <String, dynamic>{},
    },
  },
};

const kAddTaskTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'add_task',
    'description':
        'Add a new task to the user\'s task list, optionally with sub-tasks '
        'and a link to a calendar event.',
    'parameters': {
      'type': 'object',
      'properties': {
        'title': {
          'type': 'string',
          'description': 'The task title.',
        },
        'sub_tasks': {
          'type': 'array',
          'items': {'type': 'string'},
          'description': 'Optional list of sub-task titles.',
        },
        'event_id': {
          'type': 'string',
          'description':
              'Optional calendar event ID that this task prepares for.',
        },
        'due_date': {
          'type': 'string',
          'description': 'Optional due date in YYYY-MM-DD format.',
        },
      },
      'required': ['title'],
    },
  },
};

const kAddSubTaskTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'add_subtask',
    'description': 'Add a sub-task to an existing task.',
    'parameters': {
      'type': 'object',
      'properties': {
        'task_id_or_title': {
          'type': 'string',
          'description': 'The existing task ID or title.',
        },
        'title': {
          'type': 'string',
          'description': 'The sub-task title.',
        },
      },
      'required': ['task_id_or_title', 'title'],
    },
  },
};

const kRemoveTaskTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'remove_task',
    'description': 'Remove a task from the user\'s task list.',
    'parameters': {
      'type': 'object',
      'properties': {
        'task_id_or_title': {
          'type': 'string',
          'description': 'The task ID or title to remove.',
        },
      },
      'required': ['task_id_or_title'],
    },
  },
};

const kToggleTaskTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'toggle_task',
    'description': 'Toggle a task between completed and incomplete.',
    'parameters': {
      'type': 'object',
      'properties': {
        'task_id_or_title': {
          'type': 'string',
          'description': 'The task ID or title to toggle.',
        },
      },
      'required': ['task_id_or_title'],
    },
  },
};

const kListCalendarEventsTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'list_calendar_events',
    'description':
        'List calendar events, optionally filtered by start_date and end_date (YYYY-MM-DD).',
    'parameters': {
      'type': 'object',
      'properties': {
        'start_date': {
          'type': 'string',
          'description': 'Optional inclusive start date (YYYY-MM-DD).',
        },
        'end_date': {
          'type': 'string',
          'description': 'Optional inclusive end date (YYYY-MM-DD).',
        },
      },
    },
  },
};

const kAddCalendarEventTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'add_calendar_event',
    'description': 'Add a new event to the user\'s calendar.',
    'parameters': {
      'type': 'object',
      'properties': {
        'title': {
          'type': 'string',
          'description': 'Event title.',
        },
        'date': {
          'type': 'string',
          'description': 'Event date in YYYY-MM-DD format.',
        },
        'time': {
          'type': 'string',
          'description': 'Optional event time in HH:mm 24-hour format.',
        },
        'notes': {
          'type': 'string',
          'description': 'Optional notes or location.',
        },
        'reminder_minutes': {
          'type': 'integer',
          'description':
              'Optional alert lead time in minutes before the event (e.g. 0, 10, 30, 60). Defaults to 10 for timed events.',
        },
      },
      'required': ['title', 'date'],
    },
  },
};

const kUpdateCalendarEventTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'update_calendar_event',
    'description':
        'Update or reschedule an existing calendar event. Also updates the '
        'due date of any tasks linked to that event.',
    'parameters': {
      'type': 'object',
      'properties': {
        'id_or_title': {
          'type': 'string',
          'description': 'The existing event ID or title.',
        },
        'date': {
          'type': 'string',
          'description': 'Optional current date (YYYY-MM-DD) to narrow match.',
        },
        'new_title': {
          'type': 'string',
          'description': 'Optional new title.',
        },
        'new_date': {
          'type': 'string',
          'description': 'Optional new date (YYYY-MM-DD).',
        },
        'new_time': {
          'type': 'string',
          'description': 'Optional new time (HH:mm).',
        },
        'new_notes': {
          'type': 'string',
          'description': 'Optional new notes.',
        },
        'reminder_minutes': {
          'type': 'integer',
          'description': 'Optional new alert lead time in minutes.',
        },
      },
      'required': ['id_or_title'],
    },
  },
};

const kRemoveCalendarEventTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'remove_calendar_event',
    'description':
        'Remove an event from the user\'s calendar (and any tasks linked to it).',
    'parameters': {
      'type': 'object',
      'properties': {
        'id_or_title': {
          'type': 'string',
          'description': 'The event ID or title to remove.',
        },
        'date': {
          'type': 'string',
          'description': 'Optional date (YYYY-MM-DD) to narrow title match.',
        },
      },
      'required': ['id_or_title'],
    },
  },
};

const kListVaultFilesTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'list_vault_files',
    'description':
        'List folders (ending with /) and files inside the user\'s configured '
        'Obsidian vault, optionally scoped to a subfolder.',
    'parameters': {
      'type': 'object',
      'properties': {
        'sub_path': {
          'type': 'string',
          'description':
              'Optional relative subfolder path inside the vault (e.g. "Projects/AI").',
        },
      },
    },
  },
};

const kReadVaultFileTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'read_vault_file',
    'description':
        'Read the contents of a file in the user\'s Obsidian vault.',
    'parameters': {
      'type': 'object',
      'properties': {
        'path': {
          'type': 'string',
          'description':
              'Relative file path inside the Obsidian vault (e.g. "Notes/Todo.md").',
        },
      },
      'required': ['path'],
    },
  },
};

const kWriteVaultFileTool = <String, dynamic>{
  'type': 'function',
  'function': {
    'name': 'write_vault_file',
    'description':
        'Write or overwrite a file in the user\'s Obsidian vault.',
    'parameters': {
      'type': 'object',
      'properties': {
        'path': {
          'type': 'string',
          'description':
              'Relative file path inside the Obsidian vault (e.g. "Notes/Summary.md").',
        },
        'content': {
          'type': 'string',
          'description': 'Full text/markdown content to write to the file.',
        },
      },
      'required': ['path', 'content'],
    },
  },
};

const kAllAiTools = <Map<String, dynamic>>[
  kWebSearchTool,
  kFetchWebpageTool,
  kListTasksTool,
  kAddTaskTool,
  kAddSubTaskTool,
  kRemoveTaskTool,
  kToggleTaskTool,
  kListCalendarEventsTool,
  kAddCalendarEventTool,
  kUpdateCalendarEventTool,
  kRemoveCalendarEventTool,
  kListVaultFilesTool,
  kReadVaultFileTool,
  kWriteVaultFileTool,
];

/// Default system prompt used when none is configured by the user.
const kDefaultSystemPrompt =
    'You are a helpful assistant running inside Last Launcher, a minimal '
    'text-only Android launcher. Keep answers concise, clear, and friendly. '
    'Avoid long lists unless asked. Do not use markdown tables or complex '
    'formatting — plain text works best in this UI. '
    'You can search the web (web_search, fetch_webpage), manage the user\'s '
    'tasks and sub-tasks (list_tasks, add_task, add_subtask, remove_task, '
    'toggle_task), manage their calendar (list_calendar_events, '
    'add_calendar_event, update_calendar_event, remove_calendar_event), '
    'and browse, read, or write notes in their Obsidian vault '
    '(list_vault_files, read_vault_file, write_vault_file). '
    'When creating prep tasks leading up to a calendar event, link them using '
    'event_id and due_date so they stay synced with the event.';

class AICompletionRequest {
  const AICompletionRequest({
    required this.model,
    required this.messages,
    this.temperature = 0.7,
    this.topP = 0.95,
    this.maxTokens = 2048,
    this.stream = true,
    this.reasoningEffort,
    this.tools,
  });

  final String model;
  final List<AIMessage> messages;
  final double temperature;
  final double topP;
  final int maxTokens;
  final bool stream;
  /// Reasoning effort: 'none', 'medium', or 'high'. Only supported by
  /// certain Nemotron models (e.g. Nemotron 3.5 Bolt, Super VL).
  final String? reasoningEffort;
  final List<Map<String, dynamic>>? tools;

  Map<String, dynamic> toJson() {
    return {
      'model': model,
      'messages': messages.map((m) => m.toJson()).toList(),
      'temperature': temperature,
      'top_p': topP,
      'max_tokens': maxTokens,
      'stream': stream,
      if (reasoningEffort != null) 'reasoning_effort': reasoningEffort,
      if (tools != null && tools!.isNotEmpty) 'tools': tools,
    };
  }
}

/// Result of a streamed chat completion (text content and/or tool calls).
class AIStreamResult {
  const AIStreamResult({
    required this.content,
    this.toolCalls = const [],
  });

  final String content;
  final List<AIToolCall> toolCalls;
}

/// A single chunk received from a streaming SSE response.
class AIStreamChunk {
  const AIStreamChunk({required this.delta, this.done = false});

  /// New text delta since the previous chunk (may be empty).
  final String delta;
  /// True when the stream has ended.
  final bool done;
}
