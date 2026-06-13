import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/error/exceptions.dart';
import '../domain/entities/ai_tool.dart';
import '../domain/entities/chat_message.dart';
import '../domain/services/ai_chat_service.dart';

/// Calls Anthropic's Messages REST API directly, with tool use (PRD §6.5).
///
/// Raw HTTP (no official Dart SDK): `x-api-key` + `anthropic-version` headers,
/// required `max_tokens`, top-level `system`, and `tool_use`/`tool_result`
/// blocks for the agentic loop.
class AnthropicChatService implements AiChatService {
  AnthropicChatService(this._client);

  final http.Client _client;

  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _anthropicVersion = '2023-06-01';
  static const _maxTokens = 2048;
  static const _maxToolRounds = 6;

  @override
  Future<String> sendMessage({
    required String model,
    required String apiKey,
    required String systemContext,
    required List<ChatMessage> history,
    List<AiTool> tools = const [],
    ToolExecutor? onToolCall,
  }) async {
    final messages = <Map<String, dynamic>>[
      ...history.map((m) => {
            'role': m.role == ChatRole.user ? 'user' : 'assistant',
            'content': m.content,
          }),
    ];

    final toolDefs = tools
        .map((t) => {
              'name': t.name,
              'description': t.description,
              'input_schema': t.parameters,
            })
        .toList();

    for (var round = 0; round <= _maxToolRounds; round++) {
      final body = <String, dynamic>{
        'model': model,
        'max_tokens': _maxTokens,
        'system': systemContext,
        'messages': messages,
      };
      if (toolDefs.isNotEmpty) body['tools'] = toolDefs;

      final json = await _post(apiKey, body);

      if (json['stop_reason'] == 'refusal') {
        throw AiProviderException(
          'The model declined to respond to this request.',
        );
      }

      final content = (json['content'] as List<dynamic>?) ?? const [];
      final toolUses = content
          .whereType<Map<String, dynamic>>()
          .where((b) => b['type'] == 'tool_use')
          .toList();

      if (toolUses.isNotEmpty && onToolCall != null && round < _maxToolRounds) {
        // Echo the assistant turn, then return one tool_result per tool_use.
        messages.add({'role': 'assistant', 'content': content});
        final results = <Map<String, dynamic>>[];
        for (final use in toolUses) {
          final name = use['name'] as String? ?? '';
          final input = (use['input'] as Map<String, dynamic>?) ?? {};
          final result = await onToolCall(name, input);
          results.add({
            'type': 'tool_result',
            'tool_use_id': use['id'],
            'content': result,
          });
        }
        messages.add({'role': 'user', 'content': results});
        continue;
      }

      final text = content
          .whereType<Map<String, dynamic>>()
          .where((b) => b['type'] == 'text')
          .map((b) => b['text'] as String? ?? '')
          .join();
      if (text.isEmpty) throw AiProviderException('Claude returned no text.');
      return text.trim();
    }
    throw AiProviderException('Claude: tool loop did not converge.');
  }

  Future<Map<String, dynamic>> _post(
    String apiKey,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client.post(
        Uri.parse(_endpoint),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': _anthropicVersion,
        },
        body: jsonEncode(body),
      );
      if (response.statusCode != 200) {
        throw AiProviderException(
          _extractError(response.body),
          statusCode: response.statusCode,
        );
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  String _extractError(String responseBody) {
    try {
      final json = jsonDecode(responseBody) as Map<String, dynamic>;
      return (json['error'] as Map<String, dynamic>?)?['message'] as String? ??
          'Claude request failed.';
    } catch (_) {
      return 'Claude request failed.';
    }
  }
}
