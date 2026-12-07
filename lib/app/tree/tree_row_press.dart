import 'dart:async';

import 'package:flutter/material.dart';

import 'tree_gesture_policy.dart';

/// Shared row press detector (pointer id, slop, cancel, long-press cut).
///
/// Hosts the V3-06-J / Option C press semantics used by Biens so Actions does
/// not reintroduce scroll-flick taps or lost presses across rebuilds.
///
/// [onMediumHold] fires once when the hold reaches [TreeGesturePolicy.mediumPress]
/// **during** the press (before pointer up), so the info sub-line opens before
/// OEM long-press accessibility bubbles (C7 / ARCH-04-C3).
class TreeRowPressDetector extends StatefulWidget {
  const TreeRowPressDetector({
    super.key,
    required this.onPress,
    this.onMediumHold,
    required this.child,
  });

  /// Called with the held duration when a short/medium press completes on up,
  /// unless [onMediumHold] already handled the medium case.
  final ValueChanged<Duration> onPress;

  /// Optional: open consultation at the medium threshold while still holding.
  final VoidCallback? onMediumHold;

  final Widget child;

  @override
  State<TreeRowPressDetector> createState() => _TreeRowPressDetectorState();
}

class _TreeRowPressDetectorState extends State<TreeRowPressDetector> {
  int? _pointer;
  Offset? _origin;
  DateTime? _startedAt;
  var _cancelled = false;
  var _mediumHoldFired = false;
  Timer? _mediumTimer;

  void _clearMediumTimer() {
    _mediumTimer?.cancel();
    _mediumTimer = null;
  }

  void _reset() {
    _clearMediumTimer();
    _pointer = null;
    _origin = null;
    _startedAt = null;
    _cancelled = false;
    _mediumHoldFired = false;
  }

  void _armMediumTimer() {
    _clearMediumTimer();
    if (widget.onMediumHold == null) return;
    _mediumTimer = Timer(TreeGesturePolicy.mediumPress, () {
      if (!mounted || _cancelled || _pointer == null || _mediumHoldFired) {
        return;
      }
      _mediumHoldFired = true;
      widget.onMediumHold!();
    });
  }

  @override
  void dispose() {
    _clearMediumTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        if (_pointer != null) return;
        _pointer = event.pointer;
        _origin = event.localPosition;
        _startedAt = DateTime.now();
        _cancelled = false;
        _mediumHoldFired = false;
        _armMediumTimer();
      },
      onPointerMove: (event) {
        if (event.pointer != _pointer || _cancelled) return;
        final origin = _origin;
        if (origin == null) return;
        final delta = event.localPosition - origin;
        if (delta.distance > TreeGesturePolicy.dragTouchSlop) {
          _cancelled = true;
          _clearMediumTimer();
        }
      },
      onPointerCancel: (event) {
        if (event.pointer != _pointer) return;
        _reset();
      },
      onPointerUp: (event) {
        if (event.pointer != _pointer) return;
        final start = _startedAt;
        final cancelled = _cancelled;
        final mediumHoldFired = _mediumHoldFired;
        _reset();
        if (cancelled || start == null) return;
        if (mediumHoldFired) return;
        final held = DateTime.now().difference(start);
        if (held >= TreeGesturePolicy.longPress) return;
        widget.onPress(held);
      },
      child: widget.child,
    );
  }
}
