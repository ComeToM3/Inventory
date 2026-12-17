import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Shared compact tactile roulette (UX-CORR-06).
///
/// Selected value at the geometric center of the 48 dp viewport. Previous is
/// paint-masked only (no Transform). Next peeks in the lower half.
const compactRouletteHeight = 48.0;
/// Half the viewport: selected fills the middle band; next peeks below.
const compactRouletteItemExtent = 24.0;

/// Vertical wheel with native fling + snap; no keyboard, no chrome buttons.
class InventoryCompactRoulette extends StatefulWidget {
  const InventoryCompactRoulette({
    super.key,
    required this.itemCount,
    required this.selectedIndex,
    required this.labelForIndex,
    required this.onSelectedIndexChanged,
    this.itemBuilder,
    this.enabled = true,
    this.semanticsLabel,
    this.semanticsValue,
    this.viewportHeight = compactRouletteHeight,
    this.itemExtent = compactRouletteItemExtent,
    this.showChrome = true,
    this.maskTopPeek = true,
    this.dampenBallistic = false,
    this.onScrollActivity,
  });

  final int itemCount;
  final int selectedIndex;
  final String Function(int index) labelForIndex;
  final ValueChanged<int> onSelectedIndexChanged;

  /// Optional custom row (V4-14 position tree). When null, paints [labelForIndex].
  final Widget Function(BuildContext context, int index, bool selected)?
      itemBuilder;
  final bool enabled;
  final String? semanticsLabel;
  final String? semanticsValue;
  /// Defaults preserve the fiche roulette; tree quick-add may pass a tighter size.
  final double viewportHeight;
  final double itemExtent;
  /// When false (quick-add), no border / card fill — value matches tree price text.
  final bool showChrome;

  /// When true (default), paint-masks the band above the centered selection
  /// (previous peek). Position parental overlay (V4-14-C2) sets false.
  final bool maskTopPeek;

  /// When true, caps fling velocity so a flick advances few items (position
  /// hierarchy — V4-14-C4). Other compact wheels keep the default ballistic feel.
  final bool dampenBallistic;

  /// `true` while the wheel is scrolling (V4-14-C5 continuous reveal).
  final ValueChanged<bool>? onScrollActivity;

  @override
  State<InventoryCompactRoulette> createState() =>
      _InventoryCompactRouletteState();
}

class _InventoryCompactRouletteState extends State<InventoryCompactRoulette> {
  late FixedExtentScrollController _controller;
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(
      initialItem: _clampedIndex(widget.selectedIndex),
    );
  }

  @override
  void didUpdateWidget(covariant InventoryCompactRoulette oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = _clampedIndex(widget.selectedIndex);
    if (oldWidget.itemCount != widget.itemCount) {
      final old = _controller;
      _controller = FixedExtentScrollController(initialItem: next);
      old.dispose();
      return;
    }
    if (!_controller.hasClients) return;
    if (_controller.selectedItem == next) return;
    _syncing = true;
    _controller.jumpToItem(next);
    _syncing = false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _clampedIndex(int index) {
    if (widget.itemCount <= 0) return 0;
    return index.clamp(0, widget.itemCount - 1);
  }

  Widget _buildWheel(int count, bool chrome) {
    final wheel = ListWheelScrollView.useDelegate(
      controller: _controller,
      itemExtent: widget.itemExtent,
      // Flat wheel: avoids perspective lifting the selection.
      diameterRatio: 4.0,
      perspective: 0.001,
      overAndUnderCenterOpacity: 0.65,
      clipBehavior: Clip.none,
      physics: widget.dampenBallistic
          ? const _DampedFixedExtentScrollPhysics(
              parent: ClampingScrollPhysics(),
            )
          : const FixedExtentScrollPhysics(
              parent: BouncingScrollPhysics(
                decelerationRate: ScrollDecelerationRate.normal,
              ),
            ),
      onSelectedItemChanged: (index) {
        if (_syncing) return;
        widget.onSelectedIndexChanged(index);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, index) {
          if (index < 0 || index >= count) {
            return const SizedBox.shrink();
          }
          final selected = index == _clampedIndex(widget.selectedIndex);
          final custom = widget.itemBuilder;
          if (custom != null) {
            return SizedBox(
              height: widget.itemExtent,
              width: double.infinity,
              child: custom(context, index, selected),
            );
          }
          final bare = !chrome;
          return Align(
            alignment: Alignment.center,
            child: Text(
              widget.labelForIndex(index),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: selected
                    ? (bare ? FontWeight.w600 : FontWeight.w700)
                    : FontWeight.w500,
                fontSize: selected
                    ? (bare ? 14.0 : 15.0)
                    : (bare ? 11.0 : 12.0),
                height: 1.0,
                color: selected
                    ? InventoryColors.petroleumDark
                    : InventoryColors.mutedText,
              ),
            ),
          );
        },
      ),
    );
    if (!widget.maskTopPeek) return wheel;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        // Opaque from the top of the selected row downward.
        final selectedTop = bounds.height / 2 - widget.itemExtent / 2;
        final t = bounds.height <= 0
            ? 0.0
            : (selectedTop / bounds.height).clamp(0.0, 1.0);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0x00000000),
            Color(0x00000000),
            Color(0xFFFFFFFF),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, t, t, 1.0],
        ).createShader(bounds);
      },
      child: wheel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.itemCount;
    final chrome = widget.showChrome;
    final wheel = SizedBox(
      height: widget.viewportHeight,
      width: double.infinity,
      // Opaque box: the entire viewport (including masked bands) receives hits.
      child: ColoredBox(
        color: Colors.transparent,
        child: count <= 0
            ? const SizedBox.expand()
            : NotificationListener<ScrollNotification>(
                // Keep wheel scroll local — do not drive the tree ScrollView.
                onNotification: (notification) {
                  final activity = widget.onScrollActivity;
                  if (activity != null) {
                    if (notification is ScrollStartNotification) {
                      activity(true);
                    } else if (notification is ScrollEndNotification) {
                      activity(false);
                    }
                  }
                  return true;
                },
                child: _buildWheel(count, chrome),
              ),
      ),
    );

    Widget body = chrome
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: InventoryColors.outline),
              color: InventoryColors.card,
            ),
            child: wheel,
          )
        : wheel;

    // Tree raises MediaQuery.touchSlop to 56 for long-press drag. Restore the
    // platform default so small vertical moves engage this wheel (quick-add).
    if (!chrome) {
      body = MediaQuery(
        data: MediaQuery.of(context).copyWith(
          gestureSettings: const DeviceGestureSettings(touchSlop: kTouchSlop),
        ),
        child: body,
      );
    }

    return Semantics(
      label: widget.semanticsLabel,
      value: widget.semanticsValue,
      child: Opacity(
        opacity: widget.enabled ? 1 : 0.5,
        child: IgnorePointer(
          ignoring: !widget.enabled || count <= 0,
          child: body,
        ),
      ),
    );
  }
}

/// Fixed-extent snap without multi-item ballistic coast (position hierarchy).
///
/// A fling’s coasting phase is forced to velocity 0 so the wheel settles on the
/// nearest item after the drag, instead of skipping an entire DFS branch
/// (V4-14-C4 — Inventaire → Garage in one flick).
class _DampedFixedExtentScrollPhysics extends FixedExtentScrollPhysics {
  const _DampedFixedExtentScrollPhysics({super.parent});

  @override
  _DampedFixedExtentScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _DampedFixedExtentScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    return super.createBallisticSimulation(position, 0);
  }
}
