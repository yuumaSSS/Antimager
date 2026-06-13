import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/error/exceptions.dart';
import '../domain/entities/ai_tool.dart';
import '../domain/entities/chat_message.dart';
import '../domain/services/ai_chat_service.dart';

/// Calls Google's Gemini `generateContent` REST API directly, with function
/// calling (PRD §6.5).
class GeminiChatService implements AiChatService {
  GeminiChatService(this._client);

  final http.Client _client;

  static const _base =
      'https://generativelanguage.googleapis.com/v1beta/models';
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
    final uri = Uri.parse('$_base/$model:generateContent?key=$apiKey');

    final contents = <Map<String, dynamic>>[
      ...history.map((m) => {
            'role': m.role == ChatRole.user ? 'user' : 'model',
            'parts': [
              {'text': m.content},
            ],
          }),
    ];

    final toolDecls = tools
        .map((t) => {
              'name': t.name,
              'description': t.description,
              'parameters': t.parameters,
            })
        .toList();

    for (var round = 0; round <= _maxToolRounds; round++) {
      final body = <String, dynamic>{
        'system_instruction': {
          'parts': [
            {'text': systemContext},
          ],
        },
        'contents': contents,
      };
      if (toolDecls.isNotEmpty) {
        body['tools'] = [
          {'functionDeclarations': toolDecls},
        ];
      }

      final parts = await _post(uri, body);
      final functionCalls = parts
          .whereType<Map<String, dynamic>>()
          .where((p) => p['functionCall'] != null)
          .toList();

      if (functionCalls.isNotEmpty &&
          onToolCall != null &&
          round < _maxToolRounds) {
        // Echo the model's parts (incl. functionCall), then send responses.
        contents.add({'role': 'model', 'parts': parts});
        final responseParts = <Map<String, dynamic>>[];
        for (final p in functionCalls) {
          final fc = p['functionCall'] as Map<String, dynamic>;
          final name = fc['name'] as String? ?? '';
          final args = (fc['args'] as Map<String, dynamic>?) ?? {};
          final result = await onToolCall(name, args);
          final response = <String, dynamic>{
            'name': name,
            'response': {'result': result},
          };
          if (fc['id'] != null) response['id'] = fc['id'];
          responseParts.add({'functionResponse': response});
        }
        contents.add({'role': 'user', 'parts': responseParts});
        continue;
      }

      final text = parts
          .whereType<Map<String, dynamic>>()
          .map((p) => p['text'] as String? ?? '')
          .join();
      if (text.isEmpty) throw AiProviderException('Gemini returned no text.');
      return text.trim();
    }
    throw AiProviderException('Gemini: tool loop did not converge.');
  }

  /// Posts and returns the first candidate's content parts.
  Future<List<dynamic>> _post(Uri uri, Map<String, dynamic> body) async {
    try {
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (response.statusCode != 200) {
        throw AiProviderException(
          _extractError(response.body),
          statusCode: response.statusCode,
        );
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = json['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        throw AiProviderException('Gemini returned no response.');
      }
      final content =
          (candidates.first as Map<String, dynamic>)['content']
              as Map<String, dynamic>?;
      return (content?['parts'] as List<dynamic>?) ?? const [];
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
          'Gemini request failed.';
    } catch (_) {
      return 'Gemini request failed.';
    }
  }
}
