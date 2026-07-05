import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/health_profile.dart';
import '../health_ui.dart';
import '../providers/health_providers.dart';

/// Opens the glass bottom sheet to set or edit the BMI profile.
/// Resolves to true when a profile was saved.
Future<bool?> showBmiFormSheet(
  BuildContext context, {
  HealthProfile? existing,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BmiFormSheet(existing: existing),
  );
}

class _BmiFormSheet extends ConsumerStatefulWidget {
  const _BmiFormSheet({this.existing});

  final HealthProfile? existing;

  @override
  ConsumerState<_BmiFormSheet> createState() => _BmiFormSheetState();
}

class _BmiFormSheetState extends ConsumerState<_BmiFormSheet> {
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late Gender _gender;
  late bool _useLocation;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _gender = p?.gender ?? Gender.male;
    _useLocation = p?.useLocation ?? false;
    _height = TextEditingController(
      text: p == null ? '' : _trimmed(p.heightCm),
    );
    _weight = TextEditingController(
      text: p == null ? '' : _trimmed(p.weightKg),
    );
  }

  /// "170" instead of "170.0", but "62.5" stays.
  static String _trimmed(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  double? _parse(String raw) => double.tryParse(raw.trim().replaceAll(',', '.'));

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final height = _parse(_height.text);
    final weight = _parse(_weight.text);
    if (height == null || weight == null || height <= 0 || weight <= 0) {
      showGlassSnackBar(context, l.bmiInvalidInput, kind: GlassSnackKind.error);
      return;
    }

    setState(() => _saving = true);
    final result = await ref.read(healthRepositoryProvider).saveProfile(
          HealthProfile(
            gender: _gender,
            heightCm: height,
            weightKg: weight,
            useLocation: _useLocation,
            updatedAt: ref.read(clockProvider)(),
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (f) => showGlassSnackBar(context, f.message, kind: GlassSnackKind.error),
      (_) => Navigator.of(context).pop(true),
    );
  }

  /// Asks for the location permission as soon as the toggle turns on, so the
  /// system dialog appears here (with the switch as context) rather than
  /// mid-generation. Denial reverts the switch.
  Future<void> _toggleLocation(bool enabled) async {
    if (!enabled) {
      setState(() => _useLocation = false);
      return;
    }
    setState(() => _useLocation = true);
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (!mounted) return;
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => _useLocation = false);
      showGlassSnackBar(
        context,
        AppLocalizations.of(context).planLocationPermissionDenied,
        kind: GlassSnackKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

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
          child: SingleChildScrollView(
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
                  l.bmiFormTitle,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l.genderLabel, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final g in Gender.values)
                      ChoiceChip(
                        selected: _gender == g,
                        avatar: Icon(
                          g.icon,
                          size: 18,
                          color: _gender == g
                              ? Colors.white
                              : theme.colorScheme.primary,
                        ),
                        label: Text(g.label(l)),
                        selectedColor: theme.colorScheme.primary,
                        labelStyle: TextStyle(
                          color: _gender == g
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _gender = g),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _height,
                        autofocus: widget.existing == null,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(labelText: l.heightLabel),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextField(
                        controller: _weight,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(labelText: l.weightLabel),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SwitchListTile.adaptive(
                  value: _useLocation,
                  onChanged: _saving ? null : _toggleLocation,
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.place_rounded),
                  title: Text(l.bmiUseLocationTitle,
                      style: theme.textTheme.titleSmall),
                  subtitle: Text(
                    l.bmiUseLocationSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                DepthButton(
                  label: l.save,
                  onPressed: _saving ? null : _save,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
