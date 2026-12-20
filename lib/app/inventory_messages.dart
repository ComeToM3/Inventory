import 'dart:async';

import 'package:flutter/material.dart';

import 'inventory_bubble.dart';

/// Brief internal information: a compact bubble just under the AppBar,
/// shown for [InventoryInfoBubble.visibleDuration] then removed by itself.
///
/// Drawn in the root overlay so the tree never moves (V3-06-F) and ignores
/// pointers so surrounding content stays usable. A new message replaces the
/// one on screen; bubbles never stack. Decisions and blocking errors use
/// dialogs, not this channel.
void showInventoryMessage(BuildContext context, String message) {
  InventoryInfoBubble.show(context, message);
}

abstract final class InventoryInfoBubble {
  static const visibleDuration = Duration(seconds: 3);

  static OverlayEntry? _entry;
  static GlobalKey<_InfoBubbleState>? _key;

  static void show(BuildContext context, String message) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    final top = _bodyTop(context, overlay);
    final state = _key?.currentState;
    if (state != null && _entry?.mounted == true) {
      state.present(message, top);
      return;
    }
    if (_entry?.mounted == true) _entry!.remove();
    final key = GlobalKey<_InfoBubbleState>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _InfoBubble(
        key: key,
        message: message,
        top: top,
        onFinished: () {
          if (identical(_entry, entry)) {
            _entry = null;
            _key = null;
          }
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _entry = entry;
    _key = key;
    overlay.insert(entry);
  }

  /// Top of the current screen body (bottom edge of its AppBar), in [overlay]
  /// coordinates.
  static double _bodyTop(BuildContext context, OverlayState overlay) {
    final scaffold = Scaffold.maybeOf(context);
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    final scaffoldBox = scaffold?.context.findRenderObject() as RenderBox?;
    final appBarHeight = scaffold?.appBarMaxHeight;
    if (scaffold != null &&
        scaffold.hasAppBar &&
        appBarHeight != null &&
        overlayBox != null &&
        scaffoldBox != null &&
        scaffoldBox.hasSize) {
      final global = scaffoldBox.localToGlobal(Offset(0, appBarHeight));
      return overlayBox.globalToLocal(global).dy;
    }
    return MediaQuery.paddingOf(context).top + kToolbarHeight;
  }
}

class _InfoBubble extends StatefulWidget {
  const _InfoBubble({
    super.key,
    required this.message,
    required this.top,
    required this.onFinished,
  });

  final String message;
  final double top;
  final VoidCallback onFinished;

  @override
  State<_InfoBubble> createState() => _InfoBubbleState();
}

class _InfoBubbleState extends State<_InfoBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal;
  late final CurvedAnimation _stretch;
  late String _message;
  late double _top;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _message = widget.message;
    _top = widget.top;
    _reveal = AnimationController(
      vsync: this,
      duration: InventoryBubbleGeometry.revealDuration,
    );
    _stretch = CurvedAnimation(parent: _reveal, curve: Curves.easeOutCubic);
    _reveal.forward();
    _scheduleHide();
  }

  void present(String message, double top) {
    setState(() {
      _message = message;
      _top = top;
    });
    _reveal.forward();
    _scheduleHide();
  }

  void _scheduleHide() {
    _timer?.cancel();
    _timer = Timer(InventoryInfoBubble.visibleDuration, () {
      if (!mounted) return;
      _reveal.reverse().whenComplete(() {
        if (mounted && _reveal.isDismissed) widget.onFinished();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stretch.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: _top,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Padding(
            padding: InventoryBubbleGeometry.outerPadding,
            child: InventoryBubbleReveal(
              reveal: _stretch,
              child: SizedBox(
                width: double.infinity,
                child: InventoryBubbleSurface(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: InventoryBubbleGeometry.contentStart,
                      vertical: 12,
                    ),
                    child: Text(_message),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
