import 'package:flutter/material.dart';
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
  late double _cost;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _description =
        TextEditingController(text: widget.existing?.description ?? '');
    _cost = (widget.existing?.cost ?? 50).toDouble();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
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
              Row(
                children: [
                  Text(l.cost, style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(l.costValue(_cost.round()),
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: AppColors.accent)),
                ],
              ),
              Slider(
                value: _cost,
                min: AppConstants.minRewardCost.toDouble(),
                max: AppConstants.maxRewardCost.toDouble(),
                divisions: 100,
                label: '${_cost.round()}',
                onChanged: (v) => setState(() => _cost = v),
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
    final cost = _cost.round();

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).couldNotSaveReward),
        ),
      );
    }
  }
}
