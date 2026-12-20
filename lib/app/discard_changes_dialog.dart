import 'package:flutter/material.dart';

import 'app_strings.dart';
import 'inventory_dialog.dart';

Future<bool> confirmDiscardChanges(
  BuildContext context, {
  required String title,
}) =>
    confirmInventoryAction(
      context,
      title: title,
      message: AppStrings.discardMessage,
      cancelLabel: AppStrings.continueEditing,
      confirmLabel: AppStrings.discard,
    );
