import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:last_launcher/l10n/app_localizations.dart';
import 'package:last_launcher/features/modules/ai/ai_state.dart';
import 'package:last_launcher/features/settings/settings_state.dart';
import 'package:last_launcher/shared/data/app_channel.dart';
import 'package:last_launcher/shared/data/ai_models.dart';
import 'package:last_launcher/shared/widgets/fade_overflow.dart';
import 'package:last_launcher/shared/widgets/rename_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

/// Font size for chat messages — matches the launcher's text-only aesthetic.
const _chatFontSize = 20.0;

/// Chat screen for the AI assistant panel.
///
/// Contains both the chat view and the conversation selection view as
/// sub-views within the same panel. The user toggles between them via a
/// header button.
class AIScreen extends StatefulWidget {
  const AIScreen({
    super.key,
    required this.aiState,
    required this.settingsState,
    required this.appChannel,
  });

  final AIState aiState;
  final SettingsState settingsState;
  final AppChannel appChannel;

  @override
  State<AIScreen> createState() => AIScreenState();
}

class AIScreenState extends State<AIScreen>
    with WidgetsBindingObserver {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();
  bool _disposed = false;
  bool _showConversationList = false;
  bool _showReasoning = false;

  @override
  void initState() {
    super.initState();
    widget.aiState.addListener(_onAiStateChanged);
    widget.settingsState.addListener(_onSettingsChanged);
    _controller.addListener(_onTextChanged);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addObserver(this);
  }

  void _onAiStateChanged() {
    if (!_disposed && mounted) {
      setState(() {});
      _scrollToBottom();
    }
  }

  void _onSettingsChanged() {
    if (!_disposed && mounted) {
      setState(() {});
    }
  }

  void _onTextChanged() {
    if (!_disposed && mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No-op: AIState is owned by the shell and must not be disposed here.
  }

  bool dismissActions() {
    return false;
  }

  @override
  void dispose() {
    _disposed = true;
    widget.aiState.removeListener(_onAiStateChanged);
    widget.settingsState.removeListener(_onSettingsChanged);
    _controller.removeListener(_onTextChanged);
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.offset > 20 && _focusNode.hasFocus) {
      _focusNode.unfocus();
    } else if (_scrollController.offset <= 0 && !_focusNode.hasFocus) {
      _focusNode.requestFocus();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_disposed && mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(
          _scrollController.position.maxScrollExtent,
        );
      }
    });
  }

  bool get _canSend =>
      widget.aiState.hasApiKey &&
      !widget.aiState.loading &&
      _controller.text.trim().isNotEmpty;

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (!_canSend) return;
    _controller.clear();
    await widget.aiState.sendMessage(text);
  }

  Future<void> _selectConversation(String id) async {
    await widget.aiState.selectConversation(id);
    setState(() => _showConversationList = false);
    _scrollToBottom();
  }

  Future<void> _newConversation() async {
    await widget.aiState.newConversation();
    setState(() => _showConversationList = false);
    _scrollToBottom();
  }

  Future<void> _deleteConversation(String id) async {
    await widget.aiState.deleteConversation(id);
  }

  void _copyMessage(String text) {
    if (text.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _renameConversation(AIConversation conversation) async {
    final newTitle = await showRenameDialog(
      context: context,
      currentLabel: conversation.title,
      originalLabel: 'New Conversation',
    );
    if (newTitle != null && newTitle.isNotEmpty) {
      await widget.aiState.renameConversation(conversation.id, newTitle);
    }
  }

  Future<void> _pickModelAndEffort() async {
    final l10n = AppLocalizations.of(context)!;
    final currentModel = widget.settingsState.aiModel;
    final selectedModel = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.aiModel),
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in kAiModels)
                RadioListTile<String>(
                  groupValue: currentModel,
                  value: option.id,
                  onChanged: (value) => Navigator.pop(context, value),
                  title: Text(option.label),
                ),
            ],
          ),
        ],
      ),
    );
    if (selectedModel == null) return;
    await widget.settingsState.setAiModel(selectedModel);

    if (!mounted || !aiModelSupportsReasoningEffort(selectedModel)) return;
    final currentEffort = widget.settingsState.aiReasoningEffort;
    final selectedEffort = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Reasoning Effort'),
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final effort in SettingsState.aiReasoningEffortOptions)
                RadioListTile<String>(
                  groupValue: currentEffort,
                  value: effort,
                  onChanged: (value) => Navigator.pop(context, value),
                  title: Text(
                    effort[0].toUpperCase() + effort.substring(1),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
    if (selectedEffort != null) {
      await widget.settingsState.setAiReasoningEffort(selectedEffort);
    }
  }

  String _formatTimestamp(String isoString) {
    try {
      final date = DateTime.parse(isoString);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inDays == 0) {
        return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      } else if (diff.inDays == 1) {
        return 'Yesterday';
      } else {
        return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
      }
    } catch (_) {
      return isoString;
    }
  }

  Widget _buildMessage(AIMessage msg, int index) {
    final isUser = msg.role == 'user';
    final isSystem = msg.role == 'system';
    final l10n = AppLocalizations.of(context)!;

    // Skip system prompt in display.
    if (isSystem && index == 0) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final alignment = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final margin = isUser
        ? const EdgeInsets.fromLTRB(60, 8, 20, 8)
        : const EdgeInsets.fromLTRB(20, 8, 60, 8);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: () => _copyMessage(msg.content),
      child: Padding(
        padding: margin,
        child: Column(
          crossAxisAlignment: alignment,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isUser ? l10n.aiYou : l10n.aiAssistant,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurface.withAlpha(100),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (!isUser && msg.content.trim().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _copyMessage(msg.content),
                      child: Icon(
                        Icons.copy_outlined,
                        size: 13,
                        color: colorScheme.onSurface.withAlpha(110),
                      ),
                    ),
                    if (index == widget.aiState.messages.length - 1 &&
                        widget.aiState.canRetry) ...[
                      const SizedBox(width: 10),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.aiState.retryLastMessage,
                        child: Icon(
                          Icons.refresh,
                          size: 14,
                          color: colorScheme.onSurface.withAlpha(110),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            _buildRichMessageText(
              msg.content,
              TextStyle(
                fontSize: _chatFontSize,
                color: isUser
                    ? colorScheme.onSurface
                    : colorScheme.onSurface.withAlpha(230),
                height: 1.4,
                fontFamilyFallback: const [
                  'Noto Sans Math',
                  'Noto Sans Symbols',
                  'Noto Sans Symbols 2',
                  'DejaVu Sans',
                  'sans-serif',
                ],
              ),
              colorScheme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRichMessageText(
    String text,
    TextStyle baseStyle,
    ColorScheme colorScheme,
  ) {
    final codeBlockPattern = RegExp(r'```[^\n]*\n([\s\S]*?)```');
    final blocks = <Widget>[];
    var cursor = 0;

    for (final match in codeBlockPattern.allMatches(text)) {
      if (match.start > cursor) {
        final prose = text.substring(cursor, match.start).trimRight();
        if (prose.isNotEmpty) {
          blocks.add(_buildMarkdownProse(prose, baseStyle, colorScheme));
        }
      }
      final code = match.group(1)!.trimRight();
      blocks.add(
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colorScheme.onSurface.withAlpha(14),
            border: Border.all(color: colorScheme.outline),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              code,
              style: baseStyle.copyWith(
                fontFamily: 'JetBrainsMono',
                fontSize: (baseStyle.fontSize ?? _chatFontSize) * 0.8,
                height: 1.35,
              ),
            ),
          ),
        ),
      );
      cursor = match.end;
    }

    if (cursor < text.length) {
      final trailing = text.substring(cursor).trimLeft();
      if (trailing.isNotEmpty) {
        blocks.add(_buildMarkdownProse(trailing, baseStyle, colorScheme));
      }
    }

    if (blocks.isEmpty) {
      return _buildMarkdownProse(text, baseStyle, colorScheme);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: blocks,
    );
  }

  Widget _buildMarkdownProse(
    String text,
    TextStyle baseStyle,
    ColorScheme colorScheme,
  ) {
    final lines = text.split('\n');
    final lineWidgets = <Widget>[];
    final headingPattern = RegExp(r'^(#{1,3})\s+(.*)$');

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final headingMatch = headingPattern.firstMatch(line);
      if (headingMatch != null) {
        final level = headingMatch.group(1)!.length;
        final headingText = headingMatch.group(2)!;
        final scale = switch (level) {
          1 => 1.25,
          2 => 1.15,
          _ => 1.08,
        };
        final headingStyle = baseStyle.copyWith(
          fontSize: (baseStyle.fontSize ?? _chatFontSize) * scale,
          fontWeight: FontWeight.w700,
        );
        lineWidgets.add(
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 6, bottom: 2),
            child: Text.rich(
              TextSpan(
                style: headingStyle,
                children: _parseInlineSpans(headingText, headingStyle, colorScheme),
              ),
              softWrap: true,
            ),
          ),
        );
      } else {
        lineWidgets.add(
          Text.rich(
            TextSpan(
              style: baseStyle,
              children: _parseInlineSpans(line, baseStyle, colorScheme),
            ),
            softWrap: true,
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: lineWidgets,
    );
  }

  List<InlineSpan> _parseInlineSpans(
    String text,
    TextStyle baseStyle,
    ColorScheme colorScheme,
  ) {
    final pattern = RegExp(
      r'\[([^\]]+)\]\((https?://[^\s)]+)\)'
      r'|(https?://[^\s<>\]\)]+)'
      r'|\*\*([^*]+)\*\*'
      r'|\*([^*]+)\*'
      r'|`([^`]+)`',
    );
    final matches = pattern.allMatches(text).toList();
    if (matches.isEmpty) {
      return [TextSpan(text: text)];
    }

    final linkStyle = baseStyle.copyWith(
      decoration: TextDecoration.underline,
      color: colorScheme.primary,
    );

    final spans = <InlineSpan>[];
    var lastEnd = 0;
    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      if (match.group(1) != null && match.group(2) != null) {
        final label = match.group(1)!;
        final url = match.group(2)!;
        spans.add(
          TextSpan(
            text: label,
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                final uri = Uri.tryParse(url);
                if (uri != null) {
                  launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
          ),
        );
      } else if (match.group(3) != null) {
        final url = match.group(3)!;
        spans.add(
          TextSpan(
            text: url,
            style: linkStyle,
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                final uri = Uri.tryParse(url);
                if (uri != null) {
                  launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
          ),
        );
      } else if (match.group(4) != null) {
        spans.add(
          TextSpan(
            text: match.group(4)!,
            style: baseStyle.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else if (match.group(5) != null) {
        spans.add(
          TextSpan(
            text: match.group(5)!,
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else if (match.group(6) != null) {
        spans.add(
          TextSpan(
            text: match.group(6)!,
            style: baseStyle.copyWith(fontFamily: 'JetBrainsMono'),
          ),
        );
      }
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }
    return spans;
  }

  Widget _buildError() {
    if (widget.aiState.error == null) return const SizedBox.shrink();
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              widget.aiState.error!,
              style: TextStyle(
                color: colorScheme.error,
                fontSize: 13,
              ),
            ),
          ),
          if (widget.aiState.canRetry)
            Material(
              type: MaterialType.transparency,
              child: TextButton.icon(
                onPressed: widget.aiState.retryLastMessage,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.onSurface,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoKeyHint() {
    if (widget.aiState.hasApiKey) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiNoKey,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: _chatFontSize,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(130),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.aiNoKeySubtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withAlpha(100),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatView(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme colorScheme,
  ) {
    final currentModelLabel = aiModelLabel(widget.settingsState.aiModel);
    final supportsReasoning =
        aiModelSupportsReasoningEffort(widget.settingsState.aiModel);
    final effortLabel = {
      'none': 'None',
      'medium': 'Medium',
      'high': 'High',
    }[widget.settingsState.aiReasoningEffort] ?? widget.settingsState.aiReasoningEffort;
    final headerMeta = supportsReasoning
        ? '$currentModelLabel · $effortLabel'
        : currentModelLabel;
    final currentConversation = widget.aiState.currentConversation;
    final currentTitle = currentConversation?.title ?? 'New Conversation';

    return Column(
      children: [
        // Compact header showing current model, chat, and effort as text.
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.of(context).viewPadding.top + 8,
            16,
            6,
          ),
          child: Row(
            children: [
              Flexible(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _showConversationList = true),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 18,
                          color: colorScheme.onSurface.withAlpha(100)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          currentTitle,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pickModelAndEffort,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    headerMeta,
                    style: TextStyle(
                      fontSize: 11,
                      color: colorScheme.onSurface.withAlpha(120),
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: FadeOverflow(
            child: SelectionArea(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 16, bottom: 8),
                itemCount: widget.aiState.messages.length,
                itemBuilder: (context, index) {
                  return _buildMessage(widget.aiState.messages[index], index);
                },
              ),
            ),
          ),
        ),
        _buildNoKeyHint(),
        _buildError(),
        if (widget.aiState.loading)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.aiState.statusMessage ??
                            (widget.aiState.searching
                                ? 'Searching...'
                                : l10n.aiThinking),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withAlpha(150),
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    if (widget.aiState.reasoningText.isNotEmpty)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () =>
                            setState(() => _showReasoning = !_showReasoning),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            _showReasoning ? 'Hide thought' : 'Show thought',
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurface.withAlpha(120),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (_showReasoning &&
                    widget.aiState.reasoningText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxHeight: 120),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withAlpha(12),
                      border: Border.all(color: colorScheme.outline),
                    ),
                    child: SingleChildScrollView(
                      reverse: true,
                      child: Text(
                        widget.aiState.reasoningText,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurface.withAlpha(140),
                          fontStyle: FontStyle.italic,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 4),
        Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 4,
              bottom: MediaQuery.of(context).viewPadding.bottom + 8,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onSubmitted: (_) => _sendMessage(),
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.send,
                    style: TextStyle(
                      fontSize: _chatFontSize,
                      color: colorScheme.onSurface,
                    ),
                    minLines: 1,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                      isDense: true,
                      hintText: 'Ask anything...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  type: MaterialType.transparency,
                  child: widget.aiState.loading
                      ? IconButton(
                          icon: const Icon(Icons.stop_circle_outlined, size: 22),
                          tooltip: 'Stop',
                          onPressed: widget.aiState.stopGeneration,
                          color: colorScheme.onSurface,
                        )
                      : IconButton(
                          icon: const Icon(Icons.send, size: 22),
                          tooltip: l10n.actionSend,
                          onPressed: _canSend ? _sendMessage : null,
                          color: colorScheme.onSurface,
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConversationListView(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme colorScheme,
  ) {
    final conversations = widget.aiState.conversations;
    final currentId = widget.aiState.currentConversationId;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.of(context).viewPadding.top + 8,
            16,
            6,
          ),
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _showConversationList = false),
                child: Icon(Icons.arrow_back, size: 20,
                    color: colorScheme.onSurface),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.aiConversations,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: conversations.isEmpty
              ? Center(
                  child: Text(
                    l10n.aiNoConversations,
                    style: TextStyle(
                      fontSize: 18,
                      color: colorScheme.onSurface.withAlpha(130),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: conversations.length,
                  itemBuilder: (context, index) {
                    final c = conversations[index];
                    final isCurrent = c.id == currentId;
                    return Material(
                      type: MaterialType.transparency,
                      child: ListTile(
                        title: Text(
                          c.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                            color: isCurrent
                                ? colorScheme.onSurface
                                : colorScheme.onSurface.withAlpha(150),
                          ),
                        ),
                        subtitle: Text(
                          _formatTimestamp(c.updatedAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface.withAlpha(100),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isCurrent)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.check, size: 20),
                              ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              tooltip: 'Rename',
                              onPressed: () => _renameConversation(c),
                            ),
                          ],
                        ),
                        onTap: () => _selectConversation(c.id),
                        onLongPress: () => _deleteConversation(c.id),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(context).viewPadding.bottom + 12,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: Material(
              type: MaterialType.transparency,
              child: ElevatedButton.icon(
                onPressed: _newConversation,
                icon: const Icon(Icons.add, size: 20),
                label: Text(l10n.aiNewConversation),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.surface,
                  foregroundColor: colorScheme.onSurface,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: colorScheme.outline),
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: widget.settingsState.backgroundColor,
      body: _showConversationList
          ? _buildConversationListView(context, l10n, colorScheme)
          : _buildChatView(context, l10n, colorScheme),
    );
  }
}
