/// The metadata fields a reader can arrange their shelves by.
enum Facet {
  writer('Writer', 'Writers', 'Unknown writer'),
  genre('Genre', 'Genres', 'No genre'),
  publisher('Publisher', 'Publishers', 'Unknown publisher'),
  language('Language', 'Languages', 'Unknown language'),
  translator('Translator', 'Translators', 'Not translated'),
  series('Series', 'Series', 'Standalone');

  const Facet(this.label, this.plural, this.missing);
  final String label;
  final String plural;

  /// Shelf label for books with no value for this facet.
  final String missing;
}

enum BookFormat { pdf, epub }

class Book {
  Book({
    required this.id,
    required this.format,
    required this.title,
    required this.fileName,
    required this.addedAt,
    Map<Facet, String>? meta,
    this.year,
    this.notes,
    this.pageCount,
    this.hasCover = false,
    this.lastOpenedAt,
    this.progress = 0,
    this.position = 0,
    this.subPosition = 0,
  }) : meta = meta ?? {};

  final String id;
  final BookFormat format;
  String title;

  /// Original file name, kept for display only.
  final String fileName;
  final DateTime addedAt;
  final Map<Facet, String> meta;
  String? year;
  String? notes;
  int? pageCount;
  bool hasCover;
  DateTime? lastOpenedAt;

  /// 0..1 share of the book read.
  double progress;

  /// PDF: page number. EPUB: section index.
  int position;

  /// EPUB: scroll fraction inside the section.
  double subPosition;

  String? value(Facet f) {
    final v = meta[f]?.trim();
    return (v == null || v.isEmpty) ? null : v;
  }

  /// Stable per-book number used for spine colour and height.
  int get seed {
    var h = 0;
    for (final c in id.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return h;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'format': format.name,
        'title': title,
        'fileName': fileName,
        'addedAt': addedAt.toIso8601String(),
        'meta': {for (final e in meta.entries) e.key.name: e.value},
        'year': year,
        'notes': notes,
        'pageCount': pageCount,
        'hasCover': hasCover,
        'lastOpenedAt': lastOpenedAt?.toIso8601String(),
        'progress': progress,
        'position': position,
        'subPosition': subPosition,
      };

  factory Book.fromJson(Map<String, dynamic> j) {
    final rawMeta = (j['meta'] as Map?) ?? {};
    return Book(
      id: j['id'] as String,
      format: BookFormat.values.byName(j['format'] as String),
      title: j['title'] as String? ?? '',
      fileName: j['fileName'] as String? ?? '',
      addedAt: DateTime.tryParse(j['addedAt'] as String? ?? '') ?? DateTime.now(),
      meta: {
        for (final f in Facet.values)
          if (rawMeta[f.name] is String) f: rawMeta[f.name] as String,
      },
      year: j['year'] as String?,
      notes: j['notes'] as String?,
      pageCount: j['pageCount'] as int?,
      hasCover: j['hasCover'] as bool? ?? false,
      lastOpenedAt: DateTime.tryParse(j['lastOpenedAt'] as String? ?? ''),
      progress: (j['progress'] as num?)?.toDouble() ?? 0,
      position: j['position'] as int? ?? 0,
      subPosition: (j['subPosition'] as num?)?.toDouble() ?? 0,
    );
  }
}
