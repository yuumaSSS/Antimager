import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/chat_message.dart';

/// A single chat message bubble, aligned by author (PRD §6.5).
///
/// Assistant replies render Markdown (so `**bold**`, lists, code, etc. display
/// formatted) in a Claude-style serif face; the user's own messages stay plain.
/// Long-pressing a bubble copies its text to the clipboard.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message.content));
    await HapticFeedback.selectionClick();
    if (!context.mounted) return;
    showGlassSnackBar(
      context,
      AppLocalizations.of(context).copiedToClipboard,
      kind: GlassSnackKind.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = message.isUser;
    final bg = isUser
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceContainerHighest;
    final fg =
        isUser ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;

    // Claude-like reading face: the same transitional serif for both the
    // assistant's answers and the user's own messages (matching the composer).
    final baseStyle = GoogleFonts.notoSerif(textStyle: theme.textTheme.bodyLarge)
        .copyWith(color: fg, height: 1.5, fontSize: 15.5);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _copy(context),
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
      ),
    );
  }
}
