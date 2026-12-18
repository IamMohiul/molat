import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'file_store.dart';

/// Browser preview only: files live in memory for the session.
Future<FileStore> openStore() async => _MemoryFileStore();

class _MemoryFileStore implements FileStore {
  final _books = <String, Uint8List>{};
  final _covers = <String, Uint8List>{};

  @override
  Future<void> saveBook(String id, String ext, PlatformFile source) async {
    _books[id] = await source.readAsBytes();
  }

  @override
  Future<Uint8List> readBook(String id, String ext) async {
    final b = _books[id];
    if (b == null) throw StateError('This book file is no longer available.');
    return b;
  }

  @override
  String? bookPath(String id, String ext) => null;

  @override
  Future<void> saveCover(String id, Uint8List png) async => _covers[id] = png;

  @override
  Future<Uint8List?> readCover(String id) async => _covers[id];

  @override
  Future<void> delete(String id, String ext) async {
    _books.remove(id);
    _covers.remove(id);
  }
}
