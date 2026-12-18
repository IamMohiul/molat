import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// A small EPUB 2/3 reader: metadata, reading order, table of contents, images.
class EpubDoc {
  EpubDoc._(this._zip, this._opfDir);

  final Archive _zip;
  final String _opfDir;

  String? title;
  final List<String> creators = [];
  String? publisher;
  String? language;

  /// Archive paths of the HTML documents in reading order.
  final List<String> spine = [];

  /// Archive path → TOC title.
  final Map<String, String> tocTitles = {};
  String? coverPath;
  final Map<String, String> _mediaTypes = {};

  static EpubDoc open(Uint8List bytes) {
    final zip = ZipDecoder().decodeBytes(bytes);
    final container = _xml(zip, 'META-INF/container.xml');
    if (container == null) throw const FormatException('Not an EPUB: META-INF/container.xml is missing.');
    final opfPath = container.findAllElements('rootfile').firstOrNull?.getAttribute('full-path');
    if (opfPath == null) throw const FormatException('Not an EPUB: no package document.');
    final opf = _xml(zip, opfPath);
    if (opf == null) throw const FormatException('Not an EPUB: package document is unreadable.');

    final doc = EpubDoc._(zip, p.posix.dirname(opfPath));
    doc._readPackage(opf);
    return doc;
  }

  static XmlDocument? _xml(Archive zip, String path) {
    final f = zip.findFile(path);
    if (f == null) return null;
    try {
      return XmlDocument.parse(utf8.decode(f.content as List<int>, allowMalformed: true));
    } catch (_) {
      return null;
    }
  }

  String _resolve(String base, String href) {
    final clean = Uri.decodeFull(href.split('#').first);
    final dir = base == '.' ? '' : base;
    return p.posix.normalize(dir.isEmpty ? clean : p.posix.join(dir, clean));
  }

  static Iterable<XmlElement> _local(XmlNode n, String name) =>
      n.descendants.whereType<XmlElement>().where((e) => e.name.local == name);

  static String? _text(XmlNode n, String name) {
    final t = _local(n, name).firstOrNull?.innerText.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  void _readPackage(XmlDocument opf) {
    final meta = _local(opf, 'metadata').firstOrNull ?? opf;
    title = _text(meta, 'title');
    publisher = _text(meta, 'publisher');
    language = _text(meta, 'language');
    for (final c in _local(meta, 'creator')) {
      final t = c.innerText.trim();
      if (t.isNotEmpty) creators.add(t);
    }

    final manifest = <String, String>{};
    String? coverId;
    for (final m in _local(meta, 'meta')) {
      if (m.getAttribute('name') == 'cover') coverId = m.getAttribute('content');
    }
    String? navPath;
    String? ncxPath;
    for (final item in _local(opf, 'item')) {
      final id = item.getAttribute('id');
      final href = item.getAttribute('href');
      if (id == null || href == null) continue;
      final path = _resolve(_opfDir, href);
      manifest[id] = path;
      _mediaTypes[path] = item.getAttribute('media-type') ?? '';
      final props = item.getAttribute('properties') ?? '';
      if (props.contains('cover-image')) coverPath = path;
      if (props.split(' ').contains('nav')) navPath = path;
      if (_mediaTypes[path] == 'application/x-dtbncx+xml') ncxPath = path;
    }
    if (coverPath == null && coverId != null) coverPath = manifest[coverId];

    final spineEl = _local(opf, 'spine').firstOrNull;
    final tocId = spineEl?.getAttribute('toc');
    if (tocId != null && manifest[tocId] != null) ncxPath = manifest[tocId];
    for (final ref in _local(opf, 'itemref')) {
      final path = manifest[ref.getAttribute('idref')];
      if (path != null && _zip.findFile(path) != null) spine.add(path);
    }
    if (spine.isEmpty) {
      spine.addAll(manifest.values.where((v) => (_mediaTypes[v] ?? '').contains('html')));
    }

    if (navPath != null) _readNav(navPath);
    if (tocTitles.isEmpty && ncxPath != null) _readNcx(ncxPath);
  }

  void _readNav(String path) {
    final nav = _xml(_zip, path);
    if (nav == null) return;
    final dir = p.posix.dirname(path);
    final toc = _local(nav, 'nav').where((n) => (n.getAttribute('epub:type') ?? n.getAttribute('type') ?? '').contains('toc')).firstOrNull ??
        _local(nav, 'nav').firstOrNull;
    if (toc == null) return;
    for (final a in _local(toc, 'a')) {
      final href = a.getAttribute('href');
      final t = a.innerText.trim();
      if (href == null || t.isEmpty) continue;
      tocTitles.putIfAbsent(_resolve(dir, href), () => t);
    }
  }

  void _readNcx(String path) {
    final ncx = _xml(_zip, path);
    if (ncx == null) return;
    final dir = p.posix.dirname(path);
    for (final point in _local(ncx, 'navPoint')) {
      final src = _local(point, 'content').firstOrNull?.getAttribute('src');
      final label = _text(point, 'text');
      if (src == null || label == null) continue;
      tocTitles.putIfAbsent(_resolve(dir, src), () => label);
    }
  }

  Uint8List? bytesOf(String path) {
    final f = _zip.findFile(path);
    return f == null ? null : Uint8List.fromList(f.content as List<int>);
  }

  String textOf(String path) {
    final b = bytesOf(path);
    return b == null ? '' : utf8.decode(b, allowMalformed: true);
  }

  Uint8List? get coverBytes {
    final c = coverPath;
    if (c != null) {
      final b = bytesOf(c);
      if (b != null && (_mediaTypes[c] ?? 'image').startsWith('image')) return b;
    }
    // EPUB 2 books often have no declared cover: take an image whose name says cover.
    for (final f in _zip.files) {
      final n = f.name.toLowerCase();
      if (n.contains('cover') && RegExp(r'\.(jpe?g|png|gif|webp)$').hasMatch(n)) {
        return Uint8List.fromList(f.content as List<int>);
      }
    }
    return null;
  }

  /// Visible text length across the book, used to estimate a page count.
  int get textLength {
    var n = 0;
    for (final s in spine) {
      n += textOf(s).replaceAll(RegExp(r'<[^>]*>'), '').replaceAll(RegExp(r'\s+'), ' ').length;
    }
    return n;
  }

  /// The section's body HTML with images inlined, ready for an HTML widget.
  String sectionHtml(String path) {
    var html = textOf(path);
    final body = RegExp(r'<body[^>]*>([\s\S]*)</body>', caseSensitive: false).firstMatch(html);
    if (body != null) html = body[1]!;
    final dir = p.posix.dirname(path);
    return html.replaceAllMapped(
      RegExp(r'''(<(?:img|image)\b[^>]*?(?:src|xlink:href)\s*=\s*)(["'])(.*?)\2''', caseSensitive: false),
      (m) {
        final target = _resolve(dir, m[3]!);
        final bytes = bytesOf(target);
        if (bytes == null) return m[0]!;
        final mime = _mediaTypes[target]?.isNotEmpty == true ? _mediaTypes[target]! : 'image/jpeg';
        return '${m[1]}"data:$mime;base64,${base64Encode(bytes)}"';
      },
    );
  }
}
