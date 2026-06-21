import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../domain/entities/reward.dart';
import '../../domain/entities/reward_redemption.dart';
import '../providers/reward_providers.dart';

/// Create or edit a custom reward (PRD §6.3).
class RewardFormScreen extends ConsumerStatefulWidget {
  const RewardFormScreen({super.key, this.existing});

  final Reward? existing;

  @override
  ConsumerState<RewardFormScreen> createState() => _RewardFormScreenState();
}

class _RewardFormScreenState extends ConsumerState<RewardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _cost;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _description =
        TextEditingController(text: widget.existing?.description ?? '');
    _cost = TextEditingController(text: '${widget.existing?.cost ?? 50}');
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _cost.dispose();
    super.dispose();
  }

  /// Nudge the cost field by [delta], clamping to the allowed range.
  void _adjustCost(int delta) {
    final current = int.tryParse(_cost.text.trim()) ?? AppConstants.minRewardCost;
    final next = (current + delta).clamp(
      AppConstants.minRewardCost,
      AppConstants.maxRewardCost,
    );
    _cost.text = '$next';
    _cost.selection = TextSelection.collapsed(offset: _cost.text.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: glassAppBar(title: Text(_isEditing ? l.editReward : l.newReward)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l.rewardName,
                  hintText: l.rewardNameHint,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l.nameRequired : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l.descriptionOptional,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l.cost, style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: () => _adjustCost(-10),
                    icon: const Icon(Icons.remove_rounded),
                    tooltip: '-10',
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      controller: _cost,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: AppColors.accent),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration: InputDecoration(
                        suffixText: l.pointsUnit,
                        helperText: l.costRange(
                          AppConstants.minRewardCost,
                          AppConstants.maxRewardCost,
                        ),
                      ),
                      validator: (v) {
                        final c = int.tryParse(v?.trim() ?? '');
                        if (c == null ||
                            c < AppConstants.minRewardCost ||
                            c > AppConstants.maxRewardCost) {
                          return l.costRange(
                            AppConstants.minRewardCost,
                            AppConstants.maxRewardCost,
                          );
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filledTonal(
                    onPressed: () => _adjustCost(10),
                    icon: const Icon(Icons.add_rounded),
                    tooltip: '+10',
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              DepthButton(
                label: _isEditing ? l.saveChanges : l.createReward,
                color: AppColors.success,
                onPressed: _saving ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final repo = ref.read(rewardRepositoryProvider);
    final description =
        _description.text.trim().isEmpty ? null : _description.text.trim();
    final cost = int.parse(_cost.text.trim());

    final success = await () async {
      if (_isEditing) {
        final updated = widget.existing!.copyWith(
          name: _name.text.trim(),
          description: () => description,
          cost: cost,
        );
        return (await repo.updateReward(updated)).isSuccess;
      }
      final draft = RewardDraft(
        name: _name.text.trim(),
        description: description,
        cost: cost,
      );
      return (await repo.createReward(draft)).isSuccess;
    }();

    if (!mounted) return;
    setState(() => _saving = false);
    if (success) {
      Navigator.of(context).pop();
    } else {
      showGlassSnackBar(
        context,
        AppLocalizations.of(context).couldNotSaveReward,
        kind: GlassSnackKind.error,
      );
    }
  }
}
