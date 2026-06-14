import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../onboarding/presentation/tour.dart';
import '../providers/chat_controller.dart';
import '../providers/chatbot_providers.dart';
import '../widgets/chat_bubble.dart';

/// The AI assistant chat screen (PRD §6.5). Shows a setup prompt when no API key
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
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: glassAppBar(
        // Showcase the (always-present, top-anchored) title so the tour tooltip
        // stays inside the safe area instead of wrapping the whole body.
        title: tourStep(
          context,
          key: TourKeys.assistant,
          title: l.tourAssistantTitle,
          description: l.tourAssistantBody,
          tooltipPosition: TooltipPosition.bottom,
          child: Text(l.aiCoach),
        ),
        actions: [
          if (state.messages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: l.newConversation,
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
              return EmptyState(
                icon: Icons.key_rounded,
                title: l.setupCoachTitle,
                message: l.setupCoachMessage,
              );
            }
            return Column(
              children: [
                Expanded(
                  child: state.messages.isEmpty
                      ? EmptyState(
                          icon: Icons.auto_awesome_rounded,
                          title: l.askAnythingTitle,
                          message: l.askAnythingMessage,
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
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      state.error!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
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
              // Match the assistant reply face (ChatBubble): Claude-style serif.
              style: GoogleFonts.notoSerif(
                textStyle: Theme.of(context).textTheme.bodyLarge,
              ).copyWith(height: 1.5, fontSize: 15.5),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).askCoachHint,
              ),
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
