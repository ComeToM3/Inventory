import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Directory of the optional visual proofs (`INVENTORY_VISUAL_PROOF`); the
/// proof tests are skipped when it is not set.
final visualProofDir = Platform.environment['INVENTORY_VISUAL_PROOF'];

/// Loads Roboto and Material Icons from the Flutter SDK cache so that the
/// visual proof shows real glyphs instead of the test font boxes.
Future<void> loadMaterialFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final fonts = Directory('$flutterRoot/bin/cache/artifacts/material_fonts');
  Future<void> load(String family, Iterable<File> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = file.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  final roboto = fonts
      .listSync()
      .whereType<File>()
      .where((f) => f.uri.pathSegments.last.toLowerCase().startsWith('roboto-'))
      .toList();
  await load('Roboto', roboto);
  await load('MaterialIcons', [
    File('${fonts.path}/materialicons-regular.otf'),
  ]);
}

Future<void> captureBoundary(
  WidgetTester tester,
  GlobalKey key,
  String path,
) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
