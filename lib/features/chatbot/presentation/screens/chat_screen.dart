import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../providers/chat_controller.dart';
import '../providers/chatbot_providers.dart';
import '../widgets/chat_bubble.dart';

/// The AI coach chat screen (PRD §6.5). Shows a setup prompt when no API key
/// is configured, otherwise the conversation.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    ref.read(chatControllerProvider.notifier).send(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final available = ref.watch(chatbotAvailableProvider);
    final state = ref.watch(chatControllerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: glassAppBar(
        title: const Text('AI Coach'),
        actions: [
          if (state.messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'New conversation',
              onPressed: () =>
                  ref.read(chatControllerProvider.notifier).reset(),
            ),
        ],
      ),
      body: SafeArea(
        child: available.maybeWhen(
          orElse: () => const Center(child: CircularProgressIndicator()),
          data: (isAvailable) {
            if (!isAvailable) {
              return const EmptyState(
                icon: Icons.key_rounded,
                title: 'Set up your AI coach',
                message:
                    'Add an AI provider and API key in Settings to start chatting about your tasks.',
              );
            }
            return Column(
              children: [
                Expanded(
                  child: state.messages.isEmpty
                      ? const EmptyState(
                          icon: Icons.auto_awesome_rounded,
                          title: 'Ask me anything',
                          message:
                              'I can plan your day and manage tasks — e.g. '
                              '"Add \'Buy milk\' to Do First, 5 points", '
                              '"Move the report to Schedule", or "Delete the gym task".',
                        )
                      : ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          itemCount: state.messages.length,
                          itemBuilder: (_, i) =>
                              ChatBubble(message: state.messages[i]),
                        ),
                ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
                    child: Text(
                      state.error!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
                _InputBar(
                  controller: _input,
                  sending: state.isSending,
                  onSend: _send,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => sending ? null : onSend(),
              decoration: const InputDecoration(hintText: 'Ask your coach…'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          sending
              ? const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton.filled(
                  onPressed: onSend,
                  icon: const Icon(Icons.send_rounded),
                ),
        ],
      ),
    );
  }
}
