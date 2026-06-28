import 'package:flutter/material.dart';
import 'package:flutter_tilt/flutter_tilt.dart';

import '../../core/theme/app_spacing.dart';

/// Wraps a hero surface in a subtle, gyroscope-driven 3D tilt with a soft moving
/// glare — a premium "the glass panel floats and reacts to how you hold the
/// phone" feel. Touch/hover gestures are deliberately off so the child keeps its
/// own taps; only the device's motion sensors sway it (it sits still on hardware
/// without a gyroscope, and honours reduce-motion).
///
/// The tilt clips its content, which would crop a child's own drop shadow, so
/// [TiltCard] paints a static float shadow itself — pair it with a shadowless
/// child (e.g. `GlassContainer(shadow: false)`).
class TiltCard extends StatelessWidget {
  const TiltCard({
    super.key,
    required this.child,
    this.borderRadius,
    this.enabled = true,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.radius);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final on = enabled && !reduceMotion;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.32 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Tilt(
        disable: !on,
        fps: 60,
        borderRadius: radius,
        tiltConfig: const TiltConfig(
          angle: 5,
          enableGestureTouch: false,
          enableGestureHover: false,
          enableGestureSensors: true,
          sensorFactor: 6,
          leaveCurve: Curves.easeOutCubic,
          leaveDuration: Duration(milliseconds: 400),
        ),
        lightConfig: LightConfig(
          minIntensity: 0,
          maxIntensity: dark ? 0.12 : 0.22,
          spreadFactor: 6,
        ),
        shadowConfig: const ShadowConfig(disable: true),
        child: child,
      ),
    );
  }
}
