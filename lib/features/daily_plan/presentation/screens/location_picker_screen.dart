import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/plan_location.dart';

/// Full-screen native Google Maps picker for a plan entry's location.
///
/// Uses `google_maps_flutter` (the native Maps SDK). Tap anywhere to drop the
/// pin, optionally "use my location" to centre on the device, and type or
/// auto-fill a name (reverse geocoded via the platform geocoder). Returns the
/// chosen [PlanLocation] via `Navigator.pop`, or null if cancelled.
///
/// The Maps API key is provided natively (Android manifest meta-data injected
/// from the gitignored `android/maps.properties`; iOS `GMSServices` from a
/// gitignored `Secrets.plist`) — it is not committed and not entered at runtime.
/// Android's default virtual-display platform view crashes the whole app with
/// an engine NPE (`SurfaceProducerPlatformViewRenderTarget.getWidth` inside
/// `VirtualDisplayController`) when the map is disposed while a resize is in
/// flight — deterministically reproducible by popping this screen right after
/// picking. Hybrid composition skips `VirtualDisplayController` entirely.
var _hybridCompositionForced = false;
void _forceHybridComposition() {
  if (_hybridCompositionForced) return;
  _hybridCompositionForced = true;
  final impl = GoogleMapsFlutterPlatform.instance;
  if (impl is GoogleMapsFlutterAndroid) impl.useAndroidViewSurface = true;
}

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
  static const _markerId = MarkerId('picked');

  GoogleMapController? _mapController;
  final _name = TextEditingController();
  LatLng? _picked;
  bool _locating = false;
  bool _geocoding = false;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _forceHybridComposition();
    final initial = widget.initial;
    if (initial != null) {
      _picked = LatLng(initial.latitude, initial.longitude);
      _name.text = initial.name ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _mapController?.dispose();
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

  /// Searches for the place the user typed and centres the map on it. Uses the
  /// platform geocoder (`geocoding`'s [locationFromAddress]) — the device's own
  /// geocoder, NOT Google's billed Geocoding/Places API — so it stays free. No
  /// autocomplete suggestions (that would need the paid Places API); this is a
  /// type-then-submit lookup. Keeps the typed text as the location name.
  Future<void> _search() async {
    final l = AppLocalizations.of(context);
    final query = _name.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _searching = true);
    try {
      final results = await locationFromAddress(query);
      if (!mounted) return;
      if (results.isEmpty) {
        _toast(l.planLocationSearchNotFound, error: true);
        return;
      }
      final first = results.first;
      final pos = LatLng(first.latitude, first.longitude);
      setState(() => _picked = pos);
      await _mapController?.animateCamera(CameraUpdate.newLatLngZoom(pos, 16));
    } catch (_) {
      // NoResultFoundException / no geocoder / offline.
      _toast(l.planLocationSearchNotFound, error: true);
    } finally {
      if (mounted) setState(() => _searching = false);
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
      await _mapController?.animateCamera(CameraUpdate.newLatLngZoom(here, 16));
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
            onMapCreated: (controller) => _mapController = controller,
            onTap: _onTap,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            markers: {
              if (picked != null)
                Marker(
                  markerId: _markerId,
                  position: picked,
                  draggable: true,
                  onDragEnd: _onTap,
                ),
            },
          ),
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: GlassContainer(
              opaque: true,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  icon: const Icon(Icons.place_rounded),
                  hintText: l.planLocationSearchHint,
                  suffixIcon: (_geocoding || _searching)
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(Icons.search_rounded),
                          tooltip: l.planLocationSearchHint,
                          onPressed: _search,
                        ),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: SafeArea(
              top: false,
              child: GlassContainer(
                opaque: true,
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
