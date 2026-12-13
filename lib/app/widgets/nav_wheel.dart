import 'package:flutter/material.dart';

/// One destination on the [NavWheel]: its icons and label.
class NavWheelDestination {
  const NavWheelDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// A horizontal "wheel picker" of navigation destinations — a scrollable,
/// curved 3D cylinder running left↔right so any number of tabs fit comfortably.
/// The centred item is the selection.
///
/// Built from a vertical [ListWheelScrollView] rotated a quarter-turn, with each
/// item rotated back so its icon/label stay upright. Tap an item to scroll it to
/// the centre, or fling through them; [onSelected] fires with the centred index
/// (from a tap, a fling settling, or a drag passing an item).
class NavWheel extends StatelessWidget {
  const NavWheel({
    super.key,
    required this.controller,
    required this.selectedIndex,
    required this.destinations,
    required this.onSelected,
  });

  final FixedExtentScrollController controller;
  final int selectedIndex;
  final List<NavWheelDestination> destinations;
  final ValueChanged<int> onSelected;

  /// Height of the wheel bar.
  static const double height = 68;

  /// Width of one tab slot. The bar is sized to show [maxVisible] of these, so
  /// it stays a slim centred pill rather than a full-width bar.
  static const double itemExtent = 96;

  /// Maximum tabs visible at once; the rest curve away / scroll in.
  static const int maxVisible = 3;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: RotatedBox(
        quarterTurns: 3,
        child: ListWheelScrollView.useDelegate(
          controller: controller,
          itemExtent: itemExtent,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 1.7,
          perspective: 0.0038,
          overAndUnderCenterOpacity: 0.5,
          onSelectedItemChanged: onSelected,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: destinations.length,
            builder: (context, i) => RotatedBox(
              quarterTurns: 1,
              child: _NavWheelItem(
                data: destinations[i],
                selected: i == selectedIndex,
                onTap: () => onSelected(i),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Docks a nav pill at the bottom of a [Scaffold]: a horizontally-centred slot
/// whose **height shrink-wraps to the pill** and whose width is capped to
/// [NavWheel.maxVisible] slots, so the pill reads as a slim floating bar.
///
/// The `heightFactor: 1` is essential: a plain `Center`/`Align` would expand to
/// fill the *loose* height the Scaffold gives its `bottomNavigationBar` slot,
/// pushing the body to zero height (it would render the bar in the middle of an
/// otherwise blank screen). Shrink-wrapping the height keeps the body intact.
class NavWheelDock extends StatelessWidget {
  const NavWheelDock({super.key, required this.child, this.bottomInset = 10});

  /// Vertical space the docked pill occupies above the system inset. Tab
  /// screens raise their toasts by this so a snackbar never covers the pill.
  static const double clearance = NavWheel.height + 10;

  /// The pill to dock (e.g. a glass surface wrapping a [NavWheel]). It is sized
  /// to the capped width and should size its own height (typically
  /// [NavWheel.height]).
  final Widget child;

  /// Minimum gap below the pill, above the system navigation inset.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: bottomInset),
      child: Align(
        alignment: Alignment.center,
        heightFactor: 1.0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = (NavWheel.itemExtent * NavWheel.maxVisible)
                .clamp(0.0, constraints.maxWidth - 24);
            return SizedBox(width: width, child: child);
          },
        ),
      ),
    );
  }
}

class _NavWheelItem extends StatelessWidget {
  const _NavWheelItem({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final NavWheelDestination data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.0 : 0.86,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(selected ? data.selectedIcon : data.icon,
                    color: color, size: selected ? 26 : 23),
                const SizedBox(height: 2),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
