import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/book.dart';
import 'file_store.dart';
import 'folder_import.dart';
import 'importer.dart';

enum SortOrder {
  title('Title'),
  recentlyAdded('Recently added'),
  recentlyRead('Recently read');

  const SortOrder(this.label);
  final String label;
}

/// One shelf on screen: a label and the books standing on it.
class ShelfGroup {
  ShelfGroup(this.label, this.books, {this.facetValue});
  final String label;
  final List<Book> books;

  /// The facet value this shelf stands for, or null for the "missing" shelf.
  final String? facetValue;
}

/// Details typed for a book that is not on the shelf yet.
class BookDraft {
  BookDraft({this.title = '', Map<Facet, String>? meta, this.year, this.notes}) : meta = meta ?? {};
  String title;
  final Map<Facet, String> meta;
  String? year;
  String? notes;

  /// The details a file brings with it (EPUB metadata, or a title from the file name).
  factory BookDraft.fromImport(PendingImport p) => BookDraft(
        title: p.info.title ?? titleFromFileName(p.fileName),
        meta: {
          if (p.info.writer != null) Facet.writer: p.info.writer!,
          if (p.info.publisher != null) Facet.publisher: p.info.publisher!,
          if (p.info.language != null) Facet.language: p.info.language!,
        },
      );
}

/// A picked file waiting for the reader to confirm its details.
class PendingImport {
  PendingImport({required this.id, required this.format, required this.fileName, required this.info});
  final String id;
  final BookFormat format;
  final String fileName;
  final ImportInfo info;
}

class Library extends ChangeNotifier {
  Library._(this._prefs, this._files);

  static const _booksKey = 'library.books.v1';
  static const _catalogKey = 'library.catalog.v1';
  static const _viewKey = 'library.view.v1';

  final SharedPreferences _prefs;
  final FileStore _files;
  final _uuid = const Uuid();

  final List<Book> _books = [];

  /// Values added by hand (from the drawer) that no book uses yet.
  final Map<Facet, Set<String>> _catalog = {for (final f in Facet.values) f: <String>{}};
  final Map<String, Uint8List?> _coverCache = {};

  Facet? groupBy = Facet.writer;
  SortOrder sort = SortOrder.title;

  /// Drawer filter: show only books with this facet value.
  ({Facet facet, String? value})? filter;
  String query = '';

  static Future<Library> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lib = Library._(prefs, await FileStore.open());
    lib._restore();
    return lib;
  }

  void _restore() {
    final raw = _prefs.getString(_booksKey);
    if (raw != null) {
      for (final j in jsonDecode(raw) as List) {
        _books.add(Book.fromJson(Map<String, dynamic>.from(j as Map)));
      }
    }
    final cat = _prefs.getString(_catalogKey);
    if (cat != null) {
      final m = jsonDecode(cat) as Map<String, dynamic>;
      for (final f in Facet.values) {
        _catalog[f]!.addAll(((m[f.name] as List?) ?? const []).cast<String>());
      }
    }
    final view = _prefs.getString(_viewKey);
    if (view != null) {
      final v = jsonDecode(view) as Map<String, dynamic>;
      final g = v['groupBy'] as String?;
      groupBy = g == null ? null : Facet.values.asNameMap()[g];
      sort = SortOrder.values.asNameMap()[v['sort']] ?? SortOrder.title;
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_booksKey, jsonEncode(_books.map((b) => b.toJson()).toList()));
    await _prefs.setString(
      _catalogKey,
      jsonEncode({for (final e in _catalog.entries) e.key.name: e.value.toList()}),
    );
  }

  Future<void> _saveView() =>
      _prefs.setString(_viewKey, jsonEncode({'groupBy': groupBy?.name, 'sort': sort.name}));

  // ---------- reading ----------

  List<Book> get books => List.unmodifiable(_books);
  bool get isEmpty => _books.isEmpty;
  Book? byId(String id) => _books.where((b) => b.id == id).firstOrNull;

  /// Every known value for a facet: those used by books plus those added by hand.
  List<String> values(Facet f) {
    final set = <String>{..._catalog[f]!};
    for (final b in _books) {
      final v = b.value(f);
      if (v != null) set.add(v);
    }
    final list = set.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  int countFor(Facet f, String value) => _books.where((b) => b.value(f) == value).length;

  List<Book> get visibleBooks {
    final q = query.trim().toLowerCase();
    final list = _books.where((b) {
      final flt = filter;
      if (flt != null && b.value(flt.facet) != flt.value) return false;
      if (q.isEmpty) return true;
      return b.title.toLowerCase().contains(q) ||
          b.meta.values.any((v) => v.toLowerCase().contains(q));
    }).toList();
    list.sort(_compare);
    return list;
  }

  int _compare(Book a, Book b) => switch (sort) {
        SortOrder.title => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        SortOrder.recentlyAdded => b.addedAt.compareTo(a.addedAt),
        SortOrder.recentlyRead =>
          (b.lastOpenedAt ?? DateTime(0)).compareTo(a.lastOpenedAt ?? DateTime(0)),
      };

  List<ShelfGroup> get shelves {
    final books = visibleBooks;
    final g = groupBy;
    if (g == null) return books.isEmpty ? [] : [ShelfGroup('All books', books)];
    final map = <String, List<Book>>{};
    final missing = <Book>[];
    for (final b in books) {
      final v = b.value(g);
      if (v == null) {
        missing.add(b);
      } else {
        map.putIfAbsent(v, () => []).add(b);
      }
    }
    final keys = map.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      for (final k in keys) ShelfGroup(k, map[k]!, facetValue: k),
      if (missing.isNotEmpty) ShelfGroup(g.missing, missing),
    ];
  }

  // ---------- view ----------

  void setGroupBy(Facet? f) {
    groupBy = f;
    _saveView();
    notifyListeners();
  }

  void setSort(SortOrder s) {
    sort = s;
    _saveView();
    notifyListeners();
  }

  void setFilter(Facet facet, String? value) {
    filter = (facet: facet, value: value);
    notifyListeners();
  }

  void clearFilter() {
    filter = null;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  // ---------- files ----------

  static String ext(BookFormat f) => f.name;

  /// Copies a picked file into the library and reads what it can about it.
  /// The book is not on the shelf until [addBook] confirms it.
  Future<PendingImport> stage(PlatformFile file) async {
    final extName = (file.extension ?? '').toLowerCase();
    final format = switch (extName) {
      'pdf' => BookFormat.pdf,
      'epub' => BookFormat.epub,
      _ => throw FormatException('${file.name} is not a PDF or EPUB file.'),
    };
    final id = _uuid.v4();
    await _files.saveBook(id, ext(format), file);
    return _inspect(id, format, file.name);
  }

  /// Copies one book out of a picked folder into the library, like [stage].
  Future<PendingImport> stageFromFolder(FolderBook book) async {
    final format = formatOf(book.name);
    if (format == null) throw FormatException('${book.name} is not a PDF or EPUB file.');
    final id = _uuid.v4();
    final path = _files.bookPath(id, ext(format));
    if (path == null) throw UnsupportedError('Folder import needs device storage.');
    await FolderImport.copy(book, path);
    return _inspect(id, format, book.name);
  }

  Future<PendingImport> _inspect(String id, BookFormat format, String fileName) async {
    final info = await inspectBook(
      format,
      path: _files.bookPath(id, ext(format)),
      bytes: () => _files.readBook(id, ext(format)),
    );
    if (info.coverPng != null) await _files.saveCover(id, info.coverPng!);
    return PendingImport(id: id, format: format, fileName: fileName, info: info);
  }

  static BookFormat? formatOf(String fileName) {
    final n = fileName.toLowerCase();
    if (n.endsWith('.pdf')) return BookFormat.pdf;
    if (n.endsWith('.epub')) return BookFormat.epub;
    return null;
  }

  /// True when a book with this original file name is already on the shelf.
  bool hasFile(String fileName) => _books.any((b) => b.fileName == fileName);

  /// Puts several staged books on the shelf at once.
  Future<void> addBooks(List<(PendingImport, BookDraft)> items) async {
    final now = DateTime.now();
    for (final (i, (p, d)) in items.indexed) {
      _books.add(Book(
        id: p.id,
        format: p.format,
        title: d.title.trim().isEmpty ? titleFromFileName(p.fileName) : d.title.trim(),
        fileName: p.fileName,
        // Keep the folder's order when sorting by "recently added".
        addedAt: now.add(Duration(milliseconds: items.length - i)),
        meta: _tidy(d.meta),
        year: _blankToNull(d.year),
        notes: _blankToNull(d.notes),
        pageCount: p.info.pageCount,
        hasCover: p.info.coverPng != null,
      ));
    }
    await _save();
    notifyListeners();
  }

  /// Throws away a staged file the reader decided not to keep.
  Future<void> discard(PendingImport p) => _files.delete(p.id, ext(p.format));

  Future<Book> addBook(PendingImport p, {required String title, required Map<Facet, String> meta, String? year, String? notes}) async {
    final book = Book(
      id: p.id,
      format: p.format,
      title: title.trim().isEmpty ? titleFromFileName(p.fileName) : title.trim(),
      fileName: p.fileName,
      addedAt: DateTime.now(),
      meta: _tidy(meta),
      year: _blankToNull(year),
      notes: _blankToNull(notes),
      pageCount: p.info.pageCount,
      hasCover: p.info.coverPng != null,
    );
    _books.add(book);
    await _save();
    notifyListeners();
    return book;
  }

  Future<void> updateBook(Book book, {required String title, required Map<Facet, String> meta, String? year, String? notes}) async {
    if (title.trim().isNotEmpty) book.title = title.trim();
    book.meta
      ..clear()
      ..addAll(_tidy(meta));
    book.year = _blankToNull(year);
    book.notes = _blankToNull(notes);
    await _save();
    notifyListeners();
  }

  Future<void> removeBook(Book book) async {
    _books.remove(book);
    _coverCache.remove(book.id);
    await _files.delete(book.id, ext(book.format));
    await _save();
    notifyListeners();
  }

  Future<Uint8List> bookBytes(Book b) => _files.readBook(b.id, ext(b.format));
  String? bookPath(Book b) => _files.bookPath(b.id, ext(b.format));

  Uint8List? cachedCover(Book b) => _coverCache[b.id];

  Future<Uint8List?> cover(Book b) async {
    if (!b.hasCover) return null;
    if (_coverCache.containsKey(b.id)) return _coverCache[b.id];
    final c = await _files.readCover(b.id);
    _coverCache[b.id] = c;
    return c;
  }

  Future<void> saveProgress(Book b, {required int position, double subPosition = 0, required double progress}) async {
    b.position = position;
    b.subPosition = subPosition;
    b.progress = progress.clamp(0, 1);
    b.lastOpenedAt = DateTime.now();
    await _save();
    notifyListeners();
  }

  // ---------- catalog (drawer) ----------

  Future<void> addValue(Facet f, String value) async {
    final v = value.trim();
    if (v.isEmpty) return;
    _catalog[f]!.add(v);
    await _save();
    notifyListeners();
  }

  /// Renames a value everywhere it is used.
  Future<void> renameValue(Facet f, String from, String to) async {
    final t = to.trim();
    if (t.isEmpty || t == from) return;
    if (_catalog[f]!.remove(from)) _catalog[f]!.add(t);
    for (final b in _books) {
      if (b.value(f) == from) b.meta[f] = t;
    }
    if (filter?.facet == f && filter?.value == from) filter = (facet: f, value: t);
    await _save();
    notifyListeners();
  }

  /// Removes a value from the list and clears it from any book that has it.
  Future<void> removeValue(Facet f, String value) async {
    _catalog[f]!.remove(value);
    for (final b in _books) {
      if (b.value(f) == value) b.meta.remove(f);
    }
    if (filter?.facet == f && filter?.value == value) filter = null;
    await _save();
    notifyListeners();
  }

  Map<Facet, String> _tidy(Map<Facet, String> meta) => {
        for (final e in meta.entries)
          if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
      };

  static String? _blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
}
