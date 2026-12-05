import 'package:flutter/material.dart';

import 'app_strings.dart';

/// Brief temporary message. Must not change main content geometry.
void showInventoryMessage(BuildContext context, String message) {
  showInventoryMessageOn(
    ScaffoldMessenger.of(context),
    MediaQuery.of(context),
    message,
  );
}

/// Same as [showInventoryMessage] when the route is about to pop.
///
/// Uses a **floating** [SnackBar] (overlay). Do not use [MaterialBanner] here:
/// banners reserve Scaffold body height and shift the tree / scroll on show
/// and dismiss (V3-06-F).
///
/// The [media] argument is kept for call-site compatibility with the prior API.
void showInventoryMessageOn(
  ScaffoldMessengerState messenger,
  MediaQueryData media,
  String message,
) {
  messenger.hideCurrentSnackBar();
  // Clear any historical banner still pushing layout.
  messenger.clearMaterialBanners();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      duration: const Duration(seconds: 3),
      action: SnackBarAction(
        label: AppStrings.dismissMessage,
        onPressed: messenger.hideCurrentSnackBar,
      ),
    ),
  );
}
