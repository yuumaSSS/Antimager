import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/tracker.dart';
import '../providers/tracker_providers.dart';
import '../tracker_category_ui.dart';

/// Opens the glass sheet to log a step of progress on [tracker].
Future<void> showLogProgressSheet(
  BuildContext context, {
  required Tracker tracker,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LogProgressSheet(tracker: tracker),
  );
}

class _LogProgressSheet extends ConsumerStatefulWidget {
  const _LogProgressSheet({required this.tracker});

  final Tracker tracker;

  @override
  ConsumerState<_LogProgressSheet> createState() => _LogProgressSheetState();
}

class _LogProgressSheetState extends ConsumerState<_LogProgressSheet> {
  final _amount = TextEditingController(text: '1');
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _bump(int by) {
    final current = double.tryParse(_amount.text.replaceAll(',', '.')) ?? 0;
    final next = current + by;
    setState(() => _amount.text =
        next == next.roundToDouble() ? next.toInt().toString() : '$next');
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (amount == null || amount == 0) {
      showGlassSnackBar(context, l.trackerEnterAmount,
          kind: GlassSnackKind.error);
      return;
    }
    setState(() => _saving = true);
    final result = await ref.read(trackerRepositoryProvider).logProgress(
          widget.tracker.id,
          amount,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (f) => showGlassSnackBar(context, f.message, kind: GlassSnackKind.error),
      (_) => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final accent = widget.tracker.category.color;
    final unit = widget.tracker.unit;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: GlassContainer(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l.trackerLogProgress,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                widget.tracker.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  _StepButton(icon: Icons.remove_rounded, onTap: () => _bump(-1)),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _amount,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,-]')),
                      ],
                      style: theme.textTheme.headlineSmall,
                      decoration: InputDecoration(
                        suffixText: unit,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _StepButton(icon: Icons.add_rounded, onTap: () => _bump(1)),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _note,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l.trackerEntryNoteLabel),
              ),
              const SizedBox(height: AppSpacing.xl),
              DepthButton(
                label: l.trackerAddProgress,
                color: accent,
                onPressed: _saving ? null : _save,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onTap,
      icon: Icon(icon),
      iconSize: 28,
    );
  }
}
