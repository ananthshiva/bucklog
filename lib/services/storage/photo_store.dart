import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Payment and bill photos: JPEGs in the app's private folder, about 1600 px
/// on the long side. Not visible in the gallery and not in Android backups.
class PhotoStore {
  PhotoStore(this.root);

  /// `<app support>/photos`.
  final Directory root;

  static const _uuid = Uuid();
  static const longSide = 1600;

  Future<Directory> _dir() => root.create(recursive: true);

  /// Compresses [source] into the store and returns the new file's path.
  /// The source file is left alone (it may be the person's gallery photo).
  Future<String> importPhoto(String source) async {
    final dir = await _dir();
    final target = p.join(dir.path, '${_uuid.v4()}.jpg');
    final out = await FlutterImageCompress.compressAndGetFile(
      source,
      target,
      minWidth: longSide,
      minHeight: longSide,
      quality: 82,
      keepExif: false,
    );
    if (out == null) {
      // Compression unavailable for this format: keep a plain copy.
      await File(source).copy(target);
    }
    return target;
  }

  Future<void> delete(String? path) async {
    if (path == null || !isInStore(path)) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  Future<void> deleteAll(Iterable<String> paths) async {
    for (final path in paths) {
      await delete(path);
    }
  }

  bool isInStore(String path) => p.isWithin(root.path, path);
}
