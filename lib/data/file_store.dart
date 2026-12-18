import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'file_store_web.dart' if (dart.library.io) 'file_store_io.dart' as impl;

/// Where the app keeps its own copy of every imported book and its cover.
abstract class FileStore {
  static Future<FileStore> open() => impl.openStore();

  /// Copies a picked file into the library. Returns its stored key.
  Future<void> saveBook(String id, String ext, PlatformFile source);
  Future<Uint8List> readBook(String id, String ext);

  /// Local path of the stored book, when the platform has one.
  String? bookPath(String id, String ext);

  Future<void> saveCover(String id, Uint8List png);
  Future<Uint8List?> readCover(String id);

  Future<void> delete(String id, String ext);
}
