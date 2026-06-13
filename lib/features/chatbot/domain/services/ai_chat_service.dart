import '../entities/ai_tool.dart';
import '../entities/chat_message.dart';

/// Port for an on-device AI chat provider (PRD §6.5).
///
/// Each implementation calls one provider's REST API directly from the device
/// using the user's own API key — no backend server. The right implementation
/// is resolved from the user's selected provider.
///
/// When [tools] are supplied, the implementation runs an agentic loop: it sends
/// the tools to the model, executes any requested tool call via [onToolCall],
/// feeds the result back, and repeats until the model returns a final text
/// answer (bounded by an internal iteration cap).
abstract interface class AiChatService {
  /// Sends the conversation [history] plus a [systemContext] describing the
  /// user's active tasks to [model], returning the assistant's reply text.
  ///
  /// Throws [NetworkException] on connectivity errors and
  /// [AiProviderException] on provider/API errors.
  Future<String> sendMessage({
    required String model,
    required String apiKey,
    required String systemContext,
    required List<ChatMessage> history,
    List<AiTool> tools,
    ToolExecutor? onToolCall,
  });
}
