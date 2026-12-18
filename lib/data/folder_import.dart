import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A PDF or EPUB found inside a folder the reader picked.
class FolderBook {
  FolderBook({required this.uri, required this.name, this.size, this.folder = ''});
  final String uri;
  final String name;
  final int? size;

  /// Sub-folder path inside the picked folder, '' for the folder itself.
  final String folder;
}

/// Picks a folder and copies books out of it, through the Android storage access framework.
abstract final class FolderImport {
  static const _channel = MethodChannel('molat/folder');

  /// Folder import needs the Android bridge; the browser preview has none.
  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<Uri?> pickFolder() => FilePicker.pickDirectory(dialogTitle: 'Choose a folder of books');

  static Future<List<FolderBook>> list(Uri folder) async {
    final raw = await _channel.invokeListMethod<Map<Object?, Object?>>('list', {'uri': folder.toString()});
    final books = [
      for (final m in raw ?? const <Map<Object?, Object?>>[])
        FolderBook(
          uri: m['uri']! as String,
          name: m['name']! as String,
          size: (m['size'] as num?)?.toInt(),
          folder: (m['folder'] as String?) ?? '',
        ),
    ];
    books.sort((a, b) => '${a.folder}/${a.name}'.toLowerCase().compareTo('${b.folder}/${b.name}'.toLowerCase()));
    return books;
  }

  static Future<void> copy(FolderBook book, String destPath) =>
      _channel.invokeMethod<int>('copy', {'uri': book.uri, 'dest': destPath});
}
