import 'package:flutter/material.dart';

import '../../core/domain/inventory_name.dart';
import '../app_strings.dart';
import '../app_theme.dart';
import 'tree_hierarchy.dart';
import 'tree_trailing_controls.dart';

/// Inline create / rename row shared by the four tree spaces (TAC-10.1,
/// V4-REF-13-C1 D09-11): same geometry as tree rows, validation by the
/// keyboard action only, × in Zone C closes the entry.
///
/// Spaces supply their own leading icon, colors, hint and optional slot before
/// Zone C (Biens financial roulette); business commit stays in the host.
class TreeQuickEntryRow extends StatelessWidget {
  const TreeQuickEntryRow({
    super.key,
    required this.depth,
    required this.guide,
    required this.icon,
    required this.titleColor,
    required this.attachmentColor,
    required this.hintText,
    required this.controller,
    required this.focusNode,
    required this.saving,
    required this.onSubmit,
    required this.onClose,
    this.slotWidth,
    this.slot,
  });

  final int depth;
  final TreeHierarchyGuideData guide;
  final Widget icon;
  final Color titleColor;
  final Color attachmentColor;
  final String hintText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool saving;
  final VoidCallback onSubmit;
  final VoidCallback onClose;

  /// Width reserved before Zone C (Zone B); none when null.
  final double? slotWidth;
  final Widget? slot;

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 15,
      height: 1.2,
      color: titleColor,
    );
    return Padding(
      // Match ordinary rows so branch axes stay continuous.
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TreeUnconsultedIndicator(visible: false),
            TreeHierarchyGutter(
              depth: depth,
              guide: guide,
              attachmentColor: attachmentColor,
              icon: icon,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    inputDecorationTheme: const InputDecorationTheme(
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                    ),
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: !saving,
                    textInputAction: TextInputAction.done,
                    maxLength: InventoryName.maxLength,
                    cursorColor: titleColor,
                    style: textStyle,
                    decoration: InputDecoration(
                      isDense: true,
                      isCollapsed: true,
                      hintText: hintText,
                      hintStyle: textStyle.copyWith(
                        color: titleColor.withValues(alpha: 0.35),
                      ),
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                    // Override default next-focus so Suivant cannot chain submits.
                    onEditingComplete: () {},
                    onSubmitted: (_) => onSubmit(),
                  ),
                ),
              ),
            ),
            if (slotWidth != null) SizedBox(width: slotWidth, child: slot),
            SizedBox(
              width: TreeHierarchy.actionColumnWidth,
              child: Center(
                child: TreeTrailingButton(
                  semanticsLabel: AppStrings.finishEntry,
                  onPressed: saving ? null : onClose,
                  child: Icon(
                    Icons.close,
                    size: 20,
                    color: InventoryColors.petroleum,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
