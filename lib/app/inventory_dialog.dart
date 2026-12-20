import 'package:flutter/material.dart';

import 'app_strings.dart';
import 'app_theme.dart';
import 'inventory_bubble.dart';

/// Command of an [InventoryDialog]; a null [onPressed] disables it.
class InventoryDialogAction {
  const InventoryDialogAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;
}

/// Compact confirmation, warning or decision dialog (MSG-02).
///
/// Surface of the AppBar bubbles, harmony colors, content-sized height. The
/// row of commands is placed so that the primary command sits at the
/// vertical middle of the screen, whatever the dialog height, as long as the
/// dialog fits; long content scrolls.
class InventoryDialog extends StatelessWidget {
  const InventoryDialog({
    super.key,
    required this.title,
    required this.body,
    required this.primary,
    this.secondary,
    this.destructive = false,
  });

  final String title;
  final Widget body;
  final InventoryDialogAction primary;
  final InventoryDialogAction? secondary;

  /// Primary command drawn with the error role (special attention only, e.g.
  /// replacing the whole inventory; routine deletions use the harmony primary).
  final bool destructive;

  static const maxWidth = 400.0;
  static const screenMargin = 16.0;
  static const commandHeight = 44.0;
  static const _commandsPadding = EdgeInsets.fromLTRB(12, 6, 12, 10);

  /// Distance from the dialog bottom edge to the center of its commands.
  static double get commandCenterFromBottom =>
      _commandsPadding.bottom + commandHeight / 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final primaryStyle = FilledButton.styleFrom(
      minimumSize: const Size(88, commandHeight),
      maximumSize: const Size(double.infinity, commandHeight),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: destructive ? scheme.error : null,
      foregroundColor: destructive ? scheme.onError : null,
    );
    final secondaryStyle = TextButton.styleFrom(
      minimumSize: const Size(64, commandHeight),
      maximumSize: const Size(double.infinity, commandHeight),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: InventoryBubbleSurface(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Text(
                title,
                style: text.titleMedium?.copyWith(
                  color: InventoryColors.strong,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: DefaultTextStyle.merge(
                  style: text.bodyMedium?.copyWith(
                    color: InventoryColors.bodyText,
                    height: 1.35,
                  ),
                  child: body,
                ),
              ),
            ),
            Padding(
              padding: _commandsPadding,
              child: SizedBox(
                height: commandHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (secondary case final secondary?) ...[
                      Flexible(
                        child: TextButton(
                          style: secondaryStyle,
                          onPressed: secondary.onPressed,
                          child: Text(
                            secondary.label,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: FilledButton(
                        style: primaryStyle,
                        onPressed: primary.onPressed,
                        child: Text(
                          primary.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens [builder]'s [InventoryDialog] over a harmony-tinted scrim.
Future<T?> showInventoryDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: InventoryColors.scrim,
    transitionDuration: const Duration(milliseconds: 160),
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
    pageBuilder: (context, _, _) =>
        _InventoryDialogPlacement(child: Builder(builder: builder)),
  );
}

/// Yes / no confirmation: true only when [confirmLabel] is chosen.
Future<bool> confirmInventoryAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = AppStrings.cancel,
  bool destructive = false,
}) async {
  final confirmed = await showInventoryDialog<bool>(
    context: context,
    builder: (context) => InventoryDialog(
      title: title,
      body: Text(message),
      destructive: destructive,
      secondary: InventoryDialogAction(
        label: cancelLabel,
        onPressed: () => Navigator.pop(context, false),
      ),
      primary: InventoryDialogAction(
        label: confirmLabel,
        onPressed: () => Navigator.pop(context, true),
      ),
    ),
  );
  return confirmed == true;
}

/// Proportional deletion confirmation (MSG-02): one confirmation when
/// [hasUserDetails] is false, two when the sheet carries user-entered
/// information. Uses the active harmony's primary color, not error red.
Future<bool> confirmInventoryDeletion(
  BuildContext context, {
  required String title,
  required String message,
  required bool hasUserDetails,
  String? detailsLossMessage,
  String confirmLabel = AppStrings.delete,
}) async {
  final first = await confirmInventoryAction(
    context,
    title: title,
    message: message,
    confirmLabel: confirmLabel,
  );
  if (!first || !hasUserDetails || !context.mounted) return first;
  return confirmInventoryAction(
    context,
    title: AppStrings.confirmDeleteFilledSheetTitle,
    message: detailsLossMessage ?? AppStrings.deleteFilledSheetConfirmation,
    confirmLabel: AppStrings.confirmDeleteAction,
  );
}

class _InventoryDialogPlacement extends StatelessWidget {
  const _InventoryDialogPlacement({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final insets = EdgeInsets.only(
      top: media.padding.top,
      bottom: media.padding.bottom + media.viewInsets.bottom,
    );
    return CustomSingleChildLayout(
      delegate: _CommandCenteredLayout(insets),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// Puts the center of the dialog commands at the screen's vertical middle,
/// clamped so the whole dialog stays within the free area.
class _CommandCenteredLayout extends SingleChildLayoutDelegate {
  const _CommandCenteredLayout(this.insets);

  final EdgeInsets insets;

  static const _margin = InventoryDialog.screenMargin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final width = (constraints.maxWidth - 2 * _margin).clamp(
      0.0,
      InventoryDialog.maxWidth,
    );
    final height = (constraints.maxHeight - insets.vertical - 2 * _margin)
        .clamp(0.0, double.infinity);
    return BoxConstraints(maxWidth: width, minWidth: width, maxHeight: height);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final minTop = insets.top + _margin;
    final maxTop = size.height - insets.bottom - _margin - childSize.height;
    final centered =
        size.height / 2 -
        (childSize.height - InventoryDialog.commandCenterFromBottom);
    final top = maxTop < minTop ? minTop : centered.clamp(minTop, maxTop);
    return Offset((size.width - childSize.width) / 2, top);
  }

  @override
  bool shouldRelayout(_CommandCenteredLayout oldDelegate) =>
      oldDelegate.insets != insets;
}
