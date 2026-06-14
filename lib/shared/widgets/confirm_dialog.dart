import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'glass.dart';

/// Shows a simple confirm/cancel dialog. Returns true if confirmed.
///
/// [confirmLabel]/[cancelLabel] default to the localized "OK"/"Cancel" labels
/// when omitted.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final l = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => GlassDialog(
      title: title,
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel ?? l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                )
              : null,
          child: Text(confirmLabel ?? l.save),
        ),
      ],
    ),
  );
  return result ?? false;
}
