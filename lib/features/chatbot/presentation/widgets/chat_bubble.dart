import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/chat_message.dart';

/// A single chat message bubble, aligned by author (PRD §6.5).
///
/// Assistant replies render Markdown (so `**bold**`, lists, code, etc. display
/// formatted) in a Claude-style serif face; the user's own messages stay plain.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.isUser;
    final bg = isUser
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceContainerHighest;
    final fg =
        isUser ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;

    // Claude-like reading face: a transitional serif for the assistant's
    // answers, a clean sans for the user's own short messages.
    final baseStyle = (isUser
            ? GoogleFonts.inter(textStyle: theme.textTheme.bodyLarge)
            : GoogleFonts.notoSerif(textStyle: theme.textTheme.bodyLarge))
        .copyWith(color: fg, height: 1.5, fontSize: 15.5);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppSpacing.radius),
            topRight: const Radius.circular(AppSpacing.radius),
            bottomLeft: Radius.circular(isUser ? AppSpacing.radius : 4),
            bottomRight: Radius.circular(isUser ? 4 : AppSpacing.radius),
          ),
        ),
        child: isUser
            ? Text(message.content, style: baseStyle)
            : GptMarkdown(
                message.content,
                style: baseStyle,
              ),
      ),
    );
  }
}
