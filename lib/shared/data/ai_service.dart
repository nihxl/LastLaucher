import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_models.dart';

/// Client for the NVIDIA Nemotron chat completions API.
///
/// Endpoint: https://integrate.api.nvidia.com/v1/chat/completions
/// Authentication: Bearer <nvapi-... key>
///
/// Supports streaming responses via Server-Sent Events (SSE).
class AiService {
  static const _baseUrl = 'https://integrate.api.nvidia.com';
  static const _chatPath = '/v1/chat/completions';

  final http.Client _client;
  String _apiKey;

  AiService({required String apiKey, http.Client? client})
      : _apiKey = apiKey,
        _client = client ?? http.Client();

  /// Updates the bearer API key used for subsequent requests.
  void setApiKey(String apiKey) {
    _apiKey = apiKey;
  }

  /// Sends a chat completion request and streams deltas to [onDelta] as they
  /// arrive from the server. This reads the HTTP response stream incrementally
  /// so tokens are delivered to [onDelta] in real time instead of waiting for
  /// the full body.
  ///
  /// Returns an [AIStreamResult] with the accumulated text and any tool calls.
  /// Throws on network or API errors.
  Future<AIStreamResult> completeStream({
    required AICompletionRequest request,
    required void Function(String delta) onDelta,
    void Function(String delta)? onReasoningDelta,
  }) async {
    final uri = Uri.parse('$_baseUrl$_chatPath');
    final body = jsonEncode(request.toJson());

    final request_ = http.Request('POST', uri)
      ..headers.addAll({
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
      })
      ..body = body;

    final streamedResponse = await _client.send(request_);

    if (streamedResponse.statusCode >= 400) {
      final response = await http.Response.fromStream(streamedResponse);
      throw AiException(
        'API error ${streamedResponse.statusCode}: ${response.body}',
        statusCode: streamedResponse.statusCode,
      );
    }

    // Process the SSE stream incrementally.
    final fullResponse = StringBuffer();
    final toolCallBuffers = <int, _ToolCallBuffer>{};
    final stream = streamedResponse.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final line in stream) {
      if (line.startsWith('data: ')) {
        final data = line.substring(6);
        if (data == '[DONE]') break;
        try {
          final json = jsonDecode(data) as Map<String, dynamic>;
          final choices = json['choices'] as List<dynamic>?;
          if (choices == null || choices.isEmpty) continue;
          final delta =
              (choices[0] as Map<String, dynamic>)['delta'] as Map?;
          if (delta == null) continue;

          final reasoning = delta['reasoning_content'] as String?;
          if (reasoning != null && reasoning.isNotEmpty) {
            onReasoningDelta?.call(reasoning);
          }

          final content = delta['content'] as String?;
          if (content != null && content.isNotEmpty) {
            fullResponse.write(content);
            onDelta(content);
          }

          final toolCalls = delta['tool_calls'] as List<dynamic>?;
          if (toolCalls != null) {
            for (final rawCall in toolCalls) {
              final call = rawCall as Map<String, dynamic>;
              final index = call['index'] as int? ?? 0;
              final buf = toolCallBuffers.putIfAbsent(
                index,
                _ToolCallBuffer.new,
              );
              final id = call['id'] as String?;
              if (id != null && id.isNotEmpty) buf.id = id;
              final fn = call['function'] as Map<String, dynamic>?;
              if (fn != null) {
                final name = fn['name'] as String?;
                if (name != null && name.isNotEmpty) buf.name.write(name);
                final args = fn['arguments'] as String?;
                if (args != null && args.isNotEmpty) buf.arguments.write(args);
              }
            }
          }
        } on FormatException {
          // Skip malformed SSE data lines.
        }
      } else if (line.startsWith('event:') ||
          line.startsWith('id:') ||
          line.startsWith('retry:') ||
          line.isEmpty) {
        // Ignore other SSE fields and blank event separators.
        continue;
      }
    }

    final sortedIndices = toolCallBuffers.keys.toList()..sort();
    final parsedToolCalls = [
      for (final idx in sortedIndices) toolCallBuffers[idx]!.build(idx),
    ];

    return AIStreamResult(
      content: fullResponse.toString(),
      toolCalls: parsedToolCalls,
    );
  }

  /// Non-streaming convenience: sends a request and returns the full response.
  Future<String> complete(AICompletionRequest request) async {
    final uri = Uri.parse('$_baseUrl$_chatPath');
    final response = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer $_apiKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode >= 400) {
      throw AiException(
        'API error ${response.statusCode}: ${response.body}',
        statusCode: response.statusCode,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = json['choices'] as List<dynamic>;
    if (choices.isEmpty) return '';
    final firstChoice = choices[0] as Map<String, dynamic>;
    final message = firstChoice['message'] as Map<String, dynamic>;
    return message['content'] as String? ?? '';
  }

  void dispose() {
    _client.close();
  }
}

class _ToolCallBuffer {
  String id = '';
  final name = StringBuffer();
  final arguments = StringBuffer();

  AIToolCall build(int index) {
    return AIToolCall(
      id: id.isEmpty ? 'call_$index' : id,
      name: name.toString(),
      arguments: arguments.toString(),
    );
  }
}

/// Error thrown by [AiService] on API failures.
class AiException implements Exception {
  AiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AiException$statusCode: $message';
}
