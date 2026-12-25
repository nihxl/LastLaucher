import 'dart:convert';

import 'package:http/http.dart' as http;

/// Hybrid web search client for the AI assistant.
///
/// When [apiKey] is configured:
/// - Keys starting with `tvly-` use the Tavily Search API.
/// - Other keys use the Brave Web Search API.
///
/// When [apiKey] is empty, falls back to DuckDuckGo HTML search with zero
/// configuration required.
class WebSearchService {
  WebSearchService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Searches the web for [query] and returns a concise, LLM-ready summary
  /// of the top results.
  Future<String> search(String query, {String apiKey = ''}) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return 'No search query provided.';

    final trimmedKey = apiKey.trim();
    try {
      if (trimmedKey.isNotEmpty) {
        if (trimmedKey.startsWith('tvly-')) {
          return await _searchTavily(trimmedQuery, trimmedKey);
        }
        return await _searchBrave(trimmedQuery, trimmedKey);
      }
      return await _searchDuckDuckGo(trimmedQuery);
    } catch (e) {
      // If a configured API fails, fall back to DuckDuckGo before giving up.
      if (trimmedKey.isNotEmpty) {
        try {
          return await _searchDuckDuckGo(trimmedQuery);
        } catch (_) {}
      }
      return 'Web search failed: $e';
    }
  }

  Future<String> _searchTavily(String query, String apiKey) async {
    final uri = Uri.parse('https://api.tavily.com/search');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'api_key': apiKey,
        'query': query,
        'max_results': 5,
        'include_answer': true,
      }),
    );

    if (response.statusCode >= 400) {
      throw Exception('Tavily error ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final buffer = StringBuffer();
    final answer = json['answer'] as String?;
    if (answer != null && answer.trim().isNotEmpty) {
      buffer.writeln('Summary: ${answer.trim()}');
      buffer.writeln();
    }

    final results = (json['results'] as List<dynamic>?) ?? const [];
    for (final item in results.take(5)) {
      final map = item as Map<String, dynamic>;
      final title = (map['title'] as String? ?? '').trim();
      final url = (map['url'] as String? ?? '').trim();
      final content = (map['content'] as String? ?? '').trim();
      buffer.writeln('- $title ($url)');
      if (content.isNotEmpty) buffer.writeln('  $content');
    }

    final formatted = buffer.toString().trim();
    return formatted.isEmpty ? 'No results found.' : formatted;
  }

  Future<String> _searchBrave(String query, String apiKey) async {
    final uri = Uri.https('api.search.brave.com', '/res/v1/web/search', {
      'q': query,
      'count': '5',
    });
    final response = await _client.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'X-Subscription-Token': apiKey,
      },
    );

    if (response.statusCode >= 400) {
      throw Exception('Brave error ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final web = json['web'] as Map<String, dynamic>?;
    final results = (web?['results'] as List<dynamic>?) ?? const [];

    final buffer = StringBuffer();
    for (final item in results.take(5)) {
      final map = item as Map<String, dynamic>;
      final title = (map['title'] as String? ?? '').trim();
      final url = (map['url'] as String? ?? '').trim();
      final desc = (map['description'] as String? ?? '').trim();
      buffer.writeln('- $title ($url)');
      if (desc.isNotEmpty) buffer.writeln('  $desc');
    }

    final formatted = buffer.toString().trim();
    return formatted.isEmpty ? 'No results found.' : formatted;
  }

  Future<String> _searchDuckDuckGo(String query) async {
    final uri = Uri.https('html.duckduckgo.com', '/html/', {'q': query});
    final response = await _client.get(
      uri,
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36',
        'Accept': 'text/html',
      },
    );

    if (response.statusCode >= 400) {
      throw Exception('DuckDuckGo error ${response.statusCode}');
    }

    final html = response.body;
    final titleMatches = RegExp(
      r'class="result__a"[^>]*href="([^"]*)"[^>]*>([\s\S]*?)</a>',
      caseSensitive: false,
    ).allMatches(html).toList();

    final snippetMatches = RegExp(
      r'class="result__snippet"[^>]*>([\s\S]*?)</a>|class="result__snippet"[^>]*>([\s\S]*?)</span>',
      caseSensitive: false,
    ).allMatches(html).toList();

    if (titleMatches.isEmpty) {
      return 'No web results found for "$query".';
    }

    final buffer = StringBuffer();
    final count = titleMatches.length < 5 ? titleMatches.length : 5;
    for (var i = 0; i < count; i++) {
      final rawUrl = _decodeHtml(titleMatches[i].group(1) ?? '');
      final title = _stripHtml(titleMatches[i].group(2) ?? '');
      final snippet = i < snippetMatches.length
          ? _stripHtml(
              snippetMatches[i].group(1) ?? snippetMatches[i].group(2) ?? '',
            )
          : '';
      buffer.writeln('- $title ($rawUrl)');
      if (snippet.isNotEmpty) buffer.writeln('  $snippet');
    }

    final formatted = buffer.toString().trim();
    return formatted.isEmpty ? 'No results found.' : formatted;
  }

  static String _stripHtml(String input) {
    final withoutTags = input.replaceAll(RegExp(r'<[^>]*>'), ' ');
    return _decodeHtml(withoutTags).replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _decodeHtml(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&nbsp;', ' ');
  }

  /// Fetches a webpage at [url] and returns extracted readable plain text
  /// (truncated to keep LLM context compact).
  Future<String> fetchWebpage(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return 'No URL provided.';
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || (!uri.isScheme('http') && !uri.isScheme('https'))) {
      return 'Invalid URL: $trimmed';
    }

    try {
      final response = await _client.get(
        uri,
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Mobile Safari/537.36',
          'Accept': 'text/html,application/xhtml+xml,text/plain;q=0.9',
        },
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode >= 400) {
        return 'Failed to fetch $trimmed (HTTP ${response.statusCode}).';
      }

      var text = response.body;
      // Strip script, style, noscript, and svg blocks before stripping tags.
      text = text.replaceAll(
        RegExp(r'<(script|style|noscript|svg)[^>]*>[\s\S]*?</\1>',
            caseSensitive: false),
        ' ',
      );
      text = _stripHtml(text);
      if (text.isEmpty) {
        return 'Page $trimmed returned no readable text.';
      }
      const maxChars = 6000;
      if (text.length > maxChars) {
        return '${text.substring(0, maxChars)}…';
      }
      return text;
    } catch (e) {
      return 'Failed to fetch $trimmed: $e';
    }
  }

  void dispose() {
    _client.close();
  }
}
