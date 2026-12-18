import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'file_store.dart';

Future<FileStore> openStore() async {
  final root = await getApplicationSupportDirectory();
  final books = Directory(p.join(root.path, 'books'));
  final covers = Directory(p.join(root.path, 'covers'));
  await books.create(recursive: true);
  await covers.create(recursive: true);
  return _IoFileStore(books.path, covers.path);
}

class _IoFileStore implements FileStore {
  _IoFileStore(this._books, this._covers);
  final String _books;
  final String _covers;

  File _book(String id, String ext) => File(p.join(_books, '$id.$ext'));
  File _cover(String id) => File(p.join(_covers, '$id.png'));

  @override
  Future<void> saveBook(String id, String ext, PlatformFile source) async {
    final target = _book(id, ext);
    final sink = target.openWrite();
    await sink.addStream(source.readAsByteStream());
    await sink.close();
  }

  @override
  Future<Uint8List> readBook(String id, String ext) => _book(id, ext).readAsBytes();

  @override
  String? bookPath(String id, String ext) => _book(id, ext).path;

  @override
  Future<void> saveCover(String id, Uint8List png) => _cover(id).writeAsBytes(png, flush: true);

  @override
  Future<Uint8List?> readCover(String id) async {
    final f = _cover(id);
    return await f.exists() ? f.readAsBytes() : null;
  }

  @override
  Future<void> delete(String id, String ext) async {
    for (final f in [_book(id, ext), _cover(id)]) {
      if (await f.exists()) await f.delete();
    }
  }
}
