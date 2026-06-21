import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/plan_location.dart';

/// Full-screen Google Maps picker for a plan entry's location.
///
/// Tap anywhere (or drag the pin) to drop the marker, optionally "use my
/// location" to centre on the device, and type or auto-fill a name (reverse
/// geocoded). Returns the chosen [PlanLocation] via `Navigator.pop`, or null if
/// cancelled. Requires a Google Maps API key in the Android manifest — without
/// one the map tiles stay blank but coordinate picking still works.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  /// A previously-saved location to start on, if any.
  final PlanLocation? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  /// Falls back to a wide view when there's no location yet (roughly Jakarta —
  /// the project's home region — at a city zoom).
  static const _fallback = LatLng(-6.2088, 106.8456);

  GoogleMapController? _controller;
  final _name = TextEditingController();
  LatLng? _picked;
  bool _locating = false;
  bool _geocoding = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _picked = LatLng(initial.latitude, initial.longitude);
      _name.text = initial.name ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _controller?.dispose();
    super.dispose();
  }

  LatLng get _start => _picked ?? _fallback;

  Future<void> _onTap(LatLng pos) async {
    setState(() => _picked = pos);
    await _reverseGeocode(pos);
  }

  /// Looks up a human-readable address for [pos] and fills the name field when
  /// the user hasn't typed their own. Best-effort: failures are silently
  /// ignored (geocoding needs connectivity and a platform geocoder).
  Future<void> _reverseGeocode(LatLng pos) async {
    setState(() => _geocoding = true);
    try {
      final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (!mounted || places.isEmpty) return;
      final p = places.first;
      final parts = [
        p.name,
        p.street,
        p.subLocality,
        p.locality,
        p.administrativeArea,
      ].where((s) => s != null && s.trim().isNotEmpty).toSet().toList();
      final label = parts.take(3).join(', ');
      if (label.isNotEmpty) _name.text = label;
    } catch (_) {
      // No geocoder / offline — keep whatever name is there.
    } finally {
      if (mounted) setState(() => _geocoding = false);
    }
  }

  Future<void> _useMyLocation() async {
    final l = AppLocalizations.of(context);
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _toast(l.planLocationServiceOff, error: true);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _toast(l.planLocationPermissionDenied, error: true);
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      final here = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() => _picked = here);
      await _controller?.animateCamera(CameraUpdate.newLatLngZoom(here, 16));
      await _reverseGeocode(here);
    } catch (_) {
      _toast(l.planLocationError, error: true);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _toast(String message, {bool error = false}) {
    if (!mounted) return;
    showGlassSnackBar(
      context,
      message,
      kind: error ? GlassSnackKind.error : GlassSnackKind.info,
    );
  }

  void _confirm() {
    final picked = _picked;
    if (picked == null) {
      _toast(AppLocalizations.of(context).planLocationTapHint, error: true);
      return;
    }
    final name = _name.text.trim();
    Navigator.of(context).pop(
      PlanLocation(
        latitude: picked.latitude,
        longitude: picked.longitude,
        name: name.isEmpty ? null : name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final picked = _picked;

    return Scaffold(
      appBar: AppBar(title: Text(l.planLocationPickTitle)),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _start,
              zoom: _picked != null ? 16 : 11,
            ),
            onMapCreated: (c) => _controller = c,
            onTap: _onTap,
            myLocationButtonEnabled: false,
            myLocationEnabled: false,
            zoomControlsEnabled: false,
            markers: picked == null
                ? const {}
                : {
                    Marker(
                      markerId: const MarkerId('picked'),
                      position: picked,
                      draggable: true,
                      onDragEnd: _onTap,
                    ),
                  },
          ),
          // Name field + hint at the top.
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: GlassContainer(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  icon: const Icon(Icons.place_rounded),
                  hintText: l.planLocationNameHint,
                  suffixIcon: _geocoding
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
          // Bottom controls: coordinates, "use my location", confirm.
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: SafeArea(
              top: false,
              child: GlassContainer(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.my_location_rounded,
                            size: 18, color: theme.colorScheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            picked == null
                                ? l.planLocationTapHint
                                : PlanLocation(
                                        latitude: picked.latitude,
                                        longitude: picked.longitude)
                                    .coordinates,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _locating ? null : _useMyLocation,
                          icon: _locating
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : const Icon(Icons.near_me_rounded, size: 18),
                          label: Text(l.planLocationUseCurrent),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DepthButton(
                      label: l.planLocationConfirm,
                      onPressed: _confirm,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
