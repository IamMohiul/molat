import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

import '../models/book.dart';
import 'epub.dart';

/// What a book file can tell us about itself before the reader fills the form.
class ImportInfo {
  ImportInfo({this.title, this.writer, this.publisher, this.language, this.pageCount, this.coverPng});
  final String? title;
  final String? writer;
  final String? publisher;
  final String? language;
  final int? pageCount;
  final Uint8List? coverPng;
}

const _languageNames = {
  'bn': 'Bengali',
  'ben': 'Bengali',
  'en': 'English',
  'eng': 'English',
  'hi': 'Hindi',
  'ur': 'Urdu',
  'ar': 'Arabic',
  'fr': 'French',
  'de': 'German',
  'es': 'Spanish',
};

String? _languageName(String? code) {
  if (code == null || code.trim().isEmpty) return null;
  final key = code.trim().toLowerCase().split(RegExp('[-_]')).first;
  return _languageNames[key] ?? code.trim();
}

String? _clean(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

Future<ImportInfo> inspectBook(BookFormat format, {String? path, required Future<Uint8List> Function() bytes}) async {
  try {
    return switch (format) {
      BookFormat.pdf => await _inspectPdf(path: path, bytes: bytes),
      BookFormat.epub => await _inspectEpub(await bytes()),
    };
  } catch (_) {
    // A damaged or unusual file still goes on the shelf; it just arrives without extras.
    return ImportInfo();
  }
}

Future<ImportInfo> _inspectPdf({String? path, required Future<Uint8List> Function() bytes}) async {
  await pdfrxFlutterInitialize();
  final doc = path != null ? await PdfDocument.openFile(path) : await PdfDocument.openData(await bytes());
  try {
    final pages = doc.pages.length;
    Uint8List? cover;
    if (pages > 0) {
      final page = doc.pages.first;
      const w = 420;
      final h = (w * page.height / page.width).round();
      final image = await page.render(
        width: w,
        height: h,
        fullWidth: w.toDouble(),
        fullHeight: h.toDouble(),
        backgroundColor: 0xFFFFFFFF,
      );
      if (image != null) {
        final decoded = img.Image.fromBytes(
          width: image.width,
          height: image.height,
          bytes: image.pixels.buffer,
          numChannels: 4,
          order: img.ChannelOrder.bgra,
        );
        cover = Uint8List.fromList(img.encodePng(decoded));
        image.dispose();
      }
    }
    return ImportInfo(pageCount: pages, coverPng: cover);
  } finally {
    await doc.dispose();
  }
}

Future<ImportInfo> _inspectEpub(Uint8List data) async {
  final book = EpubDoc.open(data);
  Uint8List? cover;
  final raw = book.coverBytes;
  if (raw != null) {
    final decoded = img.decodeImage(raw);
    if (decoded != null) {
      final scaled = decoded.width > 600 ? img.copyResize(decoded, width: 600) : decoded;
      cover = Uint8List.fromList(img.encodePng(scaled));
    }
  }
  final chars = book.textLength;
  return ImportInfo(
    title: _clean(book.title),
    writer: book.creators.isEmpty ? null : book.creators.join(', '),
    publisher: _clean(book.publisher),
    language: _languageName(book.language),
    pageCount: chars == 0 ? null : (chars / 1800).ceil().clamp(1, 5000),
    coverPng: cover,
  );
}

/// "Pather_Panchali-final.pdf" → "Pather Panchali final"
String titleFromFileName(String name) {
  final dot = name.lastIndexOf('.');
  final base = dot > 0 ? name.substring(0, dot) : name;
  return base.replaceAll(RegExp(r'[_\-]+'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}
