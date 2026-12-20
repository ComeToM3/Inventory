import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;

import '../domain/uuid_generator.dart';
import '../profiles/inventory_profile.dart';

/// Private WebP storage for the optional goods main photo (M4.2-A).
///
/// Keeps one optimized file per active photo. SQLite stores only [relPath].
class GoodsPhotoStore {
  GoodsPhotoStore();

  /// Long-side cap for a newly optimized main photo.
  ///
  /// Shared with the image picker (`maxWidth` / `maxHeight`), which scales the
  /// source so both sides fit. Compression then targets the same long-side
  /// bound without enlarging a smaller image. Existing files are not rewritten.
  static const maxLongSide = 320;
  static const webpQuality = 80;
  static const _photosDirName = 'photos';
  static const _tempDirName = 'tmp';

  /// Media belong to the active profile (ENV-01).
  Future<Directory> _supportDir() => ProfileStorage.activeRoot();

  Future<Directory> photosDirectory() async {
    final dir = Directory(
      p.join((await _supportDir()).path, _photosDirName),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Directory> _tempDirectory() async {
    final dir = Directory(
      p.join((await photosDirectory()).path, _tempDirName),
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Absolute file for a relative path stored in SQLite (`photos/….webp`).
  Future<File?> resolve(String? relPath) async {
    if (relPath == null || relPath.isEmpty) return null;
    if (p.isAbsolute(relPath) ||
        relPath.contains('..') ||
        !relPath.startsWith('$_photosDirName/')) {
      return null;
    }
    final file = File(p.join((await _supportDir()).path, relPath));
    if (!await file.exists()) return null;
    return file;
  }

  /// Target pixel size so the long side is at most [maxLongSide].
  ///
  /// `flutter_image_compress` uses `min(w/minWidth, h/minHeight)` as its scale
  /// factor. Passing a square `320×320` therefore keeps the short side at 320
  /// and can leave the long side larger. Passing the exact target size avoids
  /// that.
  static (int width, int height) targetSize(int width, int height) {
    final longSide = math.max(width, height);
    if (longSide <= maxLongSide || width <= 0 || height <= 0) {
      return (width, height);
    }
    final scale = longSide / maxLongSide;
    return (
      math.max(1, (width / scale).round()),
      math.max(1, (height / scale).round()),
    );
  }

  Future<(int, int)> _decodeSize(File source) async {
    final bytes = await source.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final size = (image.width, image.height);
    image.dispose();
    return size;
  }

  /// Optimizes [sourcePath] into a temporary WebP under `photos/tmp/`.
  /// Does not modify the user's original gallery/camera file beyond reading.
  Future<File> optimizeToTemp(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw StateError('Source image missing');
    }
    final (srcW, srcH) = await _decodeSize(source);
    final (targetW, targetH) = targetSize(srcW, srcH);
    final tmp = await _tempDirectory();
    final target = File(p.join(tmp.path, '${generateUuidV4()}.webp'));
    final result = await FlutterImageCompress.compressAndGetFile(
      source.path,
      target.path,
      format: CompressFormat.webp,
      quality: webpQuality,
      minWidth: targetW,
      minHeight: targetH,
      keepExif: false,
    );
    if (result == null) {
      throw StateError('WebP compression failed');
    }
    final out = File(result.path);
    if (!await out.exists() || await out.length() == 0) {
      throw StateError('WebP output empty');
    }
    return out;
  }

  /// Copies a temp WebP into the permanent photos directory and returns the
  /// relative path to store in SQLite. The temp stays in place so a failed
  /// save keeps the pending photo; the caller discards it after commit.
  Future<String> promoteTemp(File tempWebp) async {
    final photos = await photosDirectory();
    final name = '${generateUuidV4()}.webp';
    final dest = File(p.join(photos.path, name));
    try {
      await tempWebp.copy(dest.path);
    } catch (_) {
      await deleteTemp(dest);
      rethrow;
    }
    return '$_photosDirName/$name';
  }

  /// Deletes temp photos left by an interrupted session. Call only when no
  /// fiche can hold a pending photo (application start).
  Future<void> discardOrphanTemps() async {
    try {
      final tmp = Directory(
        p.join((await photosDirectory()).path, _tempDirName),
      );
      if (!await tmp.exists()) return;
      await for (final entity in tmp.list()) {
        if (entity is File) await deleteTemp(entity);
      }
    } on Exception {
      // Private cleanup must never block startup.
    }
  }

  Future<void> deleteRel(String? relPath) async {
    final file = await resolve(relPath);
    if (file == null) return;
    try {
      await file.delete();
    } on FileSystemException {
      // Best-effort cleanup; DB remains source of truth for the path.
    }
  }

  Future<void> deleteTemp(File? temp) async {
    if (temp == null) return;
    try {
      if (await temp.exists()) await temp.delete();
    } on FileSystemException {
      // Ignore.
    }
  }
}
