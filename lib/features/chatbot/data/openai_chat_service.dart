import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/error/exceptions.dart';
import '../domain/entities/ai_tool.dart';
import '../domain/entities/chat_message.dart';
import '../domain/services/ai_chat_service.dart';

/// Calls OpenAI's Chat Completions REST API directly, with function/tool
/// calling (PRD §6.5).
class OpenAiChatService implements AiChatService {
  OpenAiChatService(this._client);

  final http.Client _client;

  static const _endpoint = 'https://api.openai.com/v1/chat/completions';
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
      {'role': 'system', 'content': systemContext},
      ...history.map((m) => {
            'role': m.role == ChatRole.user ? 'user' : 'assistant',
            'content': m.content,
          }),
    ];

    final toolDefs = tools
        .map((t) => {
              'type': 'function',
              'function': {
                'name': t.name,
                'description': t.description,
                'parameters': t.parameters,
              },
            })
        .toList();

    for (var round = 0; round <= _maxToolRounds; round++) {
      final body = <String, dynamic>{'model': model, 'messages': messages};
      if (toolDefs.isNotEmpty) body['tools'] = toolDefs;

      final message = await _post(apiKey, body);
      final toolCalls = message['tool_calls'] as List<dynamic>?;

      if (toolCalls != null &&
          toolCalls.isNotEmpty &&
          onToolCall != null &&
          round < _maxToolRounds) {
        // Echo the assistant turn (with its tool_calls) then each result.
        messages.add(message);
        for (final call in toolCalls.whereType<Map<String, dynamic>>()) {
          final fn = call['function'] as Map<String, dynamic>?;
          final name = fn?['name'] as String? ?? '';
          final args = _decodeArgs(fn?['arguments']);
          final result = await onToolCall(name, args);
          messages.add({
            'role': 'tool',
            'tool_call_id': call['id'],
            'content': result,
          });
        }
        continue;
      }

      final content = message['content'] as String?;
      if (content == null || content.isEmpty) {
        throw AiProviderException('OpenAI returned no text.');
      }
      return content.trim();
    }
    throw AiProviderException('OpenAI: tool loop did not converge.');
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
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode(body),
      );
      if (response.statusCode != 200) {
        throw AiProviderException(
          _extractError(response.body),
          statusCode: response.statusCode,
        );
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final choices = json['choices'] as List<dynamic>?;
      if (choices == null || choices.isEmpty) {
        throw AiProviderException('OpenAI returned no response.');
      }
      return (choices.first as Map<String, dynamic>)['message']
          as Map<String, dynamic>;
    } on SocketException {
      throw NetworkException();
    } on http.ClientException {
      throw NetworkException();
    }
  }

  Map<String, dynamic> _decodeArgs(Object? arguments) {
    if (arguments is Map<String, dynamic>) return arguments;
    if (arguments is String && arguments.trim().isNotEmpty) {
      try {
        return jsonDecode(arguments) as Map<String, dynamic>;
      } catch (_) {
        return {};
      }
    }
    return {};
  }

  String _extractError(String responseBody) {
    try {
      final json = jsonDecode(responseBody) as Map<String, dynamic>;
      return (json['error'] as Map<String, dynamic>?)?['message'] as String? ??
          'OpenAI request failed.';
    } catch (_) {
      return 'OpenAI request failed.';
    }
  }
}
