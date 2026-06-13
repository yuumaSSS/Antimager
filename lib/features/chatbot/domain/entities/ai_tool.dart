/// A provider-agnostic tool (function) the AI can call (PRD §6.5).
///
/// [parameters] is a JSON-Schema object (`{type: 'object', properties: {...},
/// required: [...]}`). Each [AiChatService] translates this into its provider's
/// tool/function-declaration format.
class AiTool {
  const AiTool({
    required this.name,
    required this.description,
    required this.parameters,
  });

  final String name;
  final String description;
  final Map<String, dynamic> parameters;
}

/// Executes a tool call by [name] with decoded [args], returning a short result
/// string that is fed back to the model (e.g. "Created task … (id: abc)").
typedef ToolExecutor = Future<String> Function(
  String name,
  Map<String, dynamic> args,
);
