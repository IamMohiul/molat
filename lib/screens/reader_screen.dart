import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import '../data/epub.dart';
import '../data/library.dart';
import '../data/scope.dart';
import '../models/book.dart';
import '../theme.dart';
import '../widgets/page_curl.dart';
import '../widgets/reader_settings.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.book});
  final Book book;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

/// Loads reading preferences and owns the reading-mode brightness for as long as a book is open.
class _ReaderScreenState extends State<ReaderScreen> {
  ReaderPrefs? _prefs;

  @override
  void initState() {
    super.initState();
    ReaderPrefs.load().then((p) {
      p.applyBrightness();
      if (mounted) setState(() => _prefs = p);
    });
  }

  @override
  void dispose() {
    ReaderPrefs.resetBrightness();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    if (prefs == null) {
      return const Scaffold(
        backgroundColor: Shelf.walnutDeep,
        body: Center(child: CircularProgressIndicator(color: Shelf.foil)),
      );
    }
    return switch (widget.book.format) {
      BookFormat.pdf => PdfReader(book: widget.book, prefs: prefs),
      BookFormat.epub => EpubReader(book: widget.book, prefs: prefs),
    };
  }
}

Future<void> _showSettings(BuildContext context, ReaderPrefs prefs, {Widget? extra}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrightnessControl(prefs: prefs),
            ?extra,
          ],
        ),
      ),
    ),
  );
}

class _PageCounter extends StatelessWidget {
  const _PageCounter({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(color: color, fontSize: 13, fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}

// ---------------------------------------------------------------- PDF

class PdfReader extends StatefulWidget {
  const PdfReader({super.key, required this.book, required this.prefs});
  final Book book;
  final ReaderPrefs prefs;

  @override
  State<PdfReader> createState() => _PdfReaderState();
}

class _PdfReaderState extends State<PdfReader> {
  /// Pages render sharper than the screen so a pinch-zoom stays crisp.
  static const _oversample = 1.5;

  late final Library _library = LibraryScope.read(context);
  final _zoom = TransformationController();
  PdfDocument? _doc;
  Object? _error;
  int _page = 1;
  Size? _viewport;
  double _dpr = 2;
  final Map<int, ui.Image> _images = {};
  final Map<int, Future<ui.Image?>> _rendering = {};
  bool _zoomed = false;
  late ForcedPaper _forced = widget.prefs.forcedPaper;

  @override
  void initState() {
    super.initState();
    _page = widget.book.position < 1 ? 1 : widget.book.position;
    _zoom.addListener(() {
      final z = _zoom.value.getMaxScaleOnAxis() > 1.01;
      if (z != _zoomed) setState(() => _zoomed = z);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    for (final i in _images.values) {
      i.dispose();
    }
    _doc?.dispose();
    _zoom.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    try {
      await pdfrxFlutterInitialize();
      final path = _library.bookPath(widget.book);
      final doc = path != null
          ? await PdfDocument.openFile(path)
          : await PdfDocument.openData(await _library.bookBytes(widget.book), sourceName: widget.book.id);
      if (!mounted) {
        doc.dispose();
        return;
      }
      setState(() {
        _doc = doc;
        _page = _page.clamp(1, math.max(1, doc.pages.length));
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  int get _pages => _doc?.pages.length ?? 0;

  /// Renders a page to fit the viewport at screen resolution.
  Future<ui.Image?> _render(int n) {
    final doc = _doc;
    final vp = _viewport;
    if (doc == null || vp == null || n < 1 || n > doc.pages.length) return Future.value(null);
    final cached = _images[n];
    if (cached != null) return Future.value(cached);
    return _rendering[n] ??= () async {
      final page = doc.pages[n - 1];
      final scale = math.min(vp.width / page.width, vp.height / page.height) * _dpr * _oversample;
      final w = (page.width * scale).round();
      final h = (page.height * scale).round();
      final img = await page.render(
        width: w,
        height: h,
        fullWidth: w.toDouble(),
        fullHeight: h.toDouble(),
        backgroundColor: 0xFFFFFFFF,
      );
      final ui.Image? image = img == null ? null : await img.createImage();
      img?.dispose();
      _rendering.remove(n);
      if (image != null) {
        if (mounted) {
          _images[n] = image;
        } else {
          image.dispose();
          return null;
        }
      }
      _evict();
      return image;
    }();
  }

  void _evict() {
    final far = _images.keys.where((k) => (k - _page).abs() > 2).toList();
    for (final k in far) {
      _images.remove(k)?.dispose();
    }
  }

  void _preload() {
    _render(_page + 1);
    _render(_page - 1);
  }

  void _save() {
    _library.saveProgress(
      widget.book,
      position: _page,
      progress: _pages <= 1 ? 1 : (_page - 1) / (_pages - 1),
    );
  }

  Future<bool> _turn(bool forward) async {
    final next = _page + (forward ? 1 : -1);
    if (next < 1 || next > _pages) return false;
    await _render(next);
    if (!mounted) return false;
    setState(() => _page = next);
    _save();
    _preload();
    return true;
  }

  Future<void> _goToPage() async {
    final c = TextEditingController();
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Go to page'),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Page (1–$_pages)'),
          onSubmitted: (v) => Navigator.pop(ctx, int.tryParse(v)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, int.tryParse(c.text)), child: const Text('Go')),
        ],
      ),
    );
    if (n == null || n < 1 || n > _pages) return;
    await _render(n);
    if (!mounted) return;
    setState(() => _page = n);
    _save();
    _preload();
  }

  void _onViewport(Size vp) {
    if (_viewport == vp) return;
    _viewport = vp;
    for (final i in _images.values) {
      i.dispose();
    }
    _images.clear();
    _rendering.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _render(_page).then((_) {
        if (mounted) setState(() {});
      });
      _preload();
    });
  }

  @override
  Widget build(BuildContext context) {
    _dpr = MediaQuery.devicePixelRatioOf(context);
    final pages = _pages;
    return Scaffold(
      backgroundColor: Shelf.walnutDeep,
      appBar: AppBar(
        title: Text(
          widget.book.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: foilSerif(size: 18, color: Shelf.parchment),
        ),
        actions: [
          if (pages > 0)
            IconButton(tooltip: 'Go to page', icon: const Icon(Icons.find_in_page_outlined), onPressed: _goToPage),
          IconButton(
            tooltip: 'Reading settings',
            icon: const Icon(Icons.tune),
            onPressed: () => _showSettings(
              context,
              widget.prefs,
              extra: ForcedPaperControl(prefs: widget.prefs, onChanged: (f) => setState(() => _forced = f)),
            ),
          ),
        ],
      ),
      body: _error != null
          ? _ReaderError(error: _error!)
          : _doc == null
              ? const Center(child: CircularProgressIndicator(color: Shelf.foil))
              : LayoutBuilder(
                  builder: (context, c) {
                    _onViewport(Size(c.maxWidth - 16, c.maxHeight - 16));
                    final image = _images[_page];
                    final filter = _forced.filter;
                    // The printed page's own rectangle, so only the page turns, not the margins.
                    final pageRect = image == null
                        ? null
                        : Rect.fromCenter(
                            center: Offset(c.maxWidth / 2, c.maxHeight / 2),
                            width: image.width / (_dpr * _oversample),
                            height: image.height / (_dpr * _oversample),
                          );
                    Widget pageImage(ui.Image img) {
                      final raw = RawImage(
                        image: img,
                        width: img.width / (_dpr * _oversample),
                        height: img.height / (_dpr * _oversample),
                        filterQuality: FilterQuality.medium,
                      );
                      return filter == null ? raw : ColorFiltered(colorFilter: filter, child: raw);
                    }

                    return PageCurlView(
                      enabled: !_zoomed,
                      pageRect: pageRect,
                      paperBack: _forced.paper ?? const Color(0xFFF7F5F0),
                      onTurn: _turn,
                      child: Container(
                        color: Shelf.walnutDeep,
                        padding: const EdgeInsets.all(8),
                        child: InteractiveViewer(
                          transformationController: _zoom,
                          minScale: 1,
                          maxScale: 4,
                          panEnabled: _zoomed,
                          child: Center(
                            child: image == null
                                ? const CircularProgressIndicator(color: Shelf.foil)
                                : pageImage(image),
                          ),
                        ),
                      ),
                    );
                  },
                ),
      bottomNavigationBar: pages == 0
          ? null
          : SafeArea(
              child: SizedBox(
                height: 40,
                child: Center(child: _PageCounter(text: 'Page $_page of $pages', color: Shelf.parchmentDim)),
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------- EPUB

class _Section {
  _Section(this.href, this.html, this.title);
  final String href;
  final String html;
  String? title;
}

enum ReadingTheme {
  night('Night', Shelf.walnutDeep, Shelf.parchment, Color(0xFF2E221B)),
  paper('Paper', Color(0xFFF1E7D2), Color(0xFF2A1D17), Color(0xFFE4D7BD)),
  day('Day', Color(0xFFFFFFFF), Color(0xFF1B1B1B), Color(0xFFEDEDED));

  const ReadingTheme(this.label, this.background, this.ink, this.paperBack);
  final String label;
  final Color background;
  final Color ink;

  /// Colour of the back of a page as it turns.
  final Color paperBack;
}

class EpubReader extends StatefulWidget {
  const EpubReader({super.key, required this.book, required this.prefs});
  final Book book;
  final ReaderPrefs prefs;

  @override
  State<EpubReader> createState() => _EpubReaderState();
}

class _EpubReaderState extends State<EpubReader> {
  static const _pad = EdgeInsets.fromLTRB(22, 18, 22, 18);

  late final Library _library = LibraryScope.read(context);
  final _scroll = ScrollController();
  List<_Section>? _sections;
  Object? _error;
  int _index = 0;
  int _page = 0;
  late double _fontSize = widget.prefs.fontSize;
  late ReadingTheme _theme = ReadingTheme.values.asNameMap()[widget.prefs.theme] ?? ReadingTheme.night;
  late ForcedPaper _forced = widget.prefs.forcedPaper;
  double _viewportHeight = 0;

  /// The chosen page colour, unless a forced page colour overrides it.
  ReadingTheme get _effectiveTheme => switch (_forced) {
        ForcedPaper.off => _theme,
        ForcedPaper.dark => ReadingTheme.night,
        ForcedPaper.vintage => ReadingTheme.paper,
      };

  @override
  void initState() {
    super.initState();
    _index = widget.book.position;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final bytes = await _library.bookBytes(widget.book);
      final doc = EpubDoc.open(bytes);
      final sections = [
        for (final path in doc.spine) _Section(path, doc.sectionHtml(path), doc.tocTitles[path]),
      ];
      if (!mounted) return;
      setState(() {
        _sections = sections;
        _index = _index.clamp(0, sections.isEmpty ? 0 : sections.length - 1);
      });
      await _settle();
      _jumpToFraction(widget.book.subPosition);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Waits until the current section has been laid out, so its length is known.
  Future<void> _settle() async {
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
  }

  double get _lineHeight => _fontSize * 1.75;

  /// One page is a screenful less about a line, so a line cut at the bottom shows whole on the next page.
  double get _step => math.max(1, _viewportHeight - _pad.vertical - _lineHeight * 1.2);

  double get _maxExtent => _scroll.hasClients ? _scroll.position.maxScrollExtent : 0;

  int get _pageCount => _maxExtent <= 0 ? 1 : (_maxExtent / _step).ceil() + 1;

  void _showPage(int p) {
    _page = p.clamp(0, _pageCount - 1);
    if (_scroll.hasClients) _scroll.jumpTo(math.min(_page * _step, _maxExtent));
  }

  void _jumpToFraction(double f) {
    if (!mounted) return;
    setState(() => _showPage((f * (_pageCount - 1)).round()));
    _persist();
  }

  double get _fraction => _pageCount <= 1 ? 0 : _page / (_pageCount - 1);

  void _persist() {
    final s = _sections;
    if (s == null || s.isEmpty) return;
    final f = _fraction;
    _library.saveProgress(widget.book, position: _index, subPosition: f, progress: (_index + f) / s.length);
  }

  Future<bool> _turn(bool forward) async {
    final s = _sections;
    if (s == null || s.isEmpty) return false;
    if (forward) {
      if (_page < _pageCount - 1) {
        setState(() => _showPage(_page + 1));
      } else if (_index < s.length - 1) {
        setState(() {
          _index++;
          _page = 0;
        });
        await _settle();
        if (_scroll.hasClients) _scroll.jumpTo(0);
      } else {
        return false;
      }
    } else {
      if (_page > 0) {
        setState(() => _showPage(_page - 1));
      } else if (_index > 0) {
        setState(() => _index--);
        await _settle();
        setState(() => _showPage(_pageCount - 1));
      } else {
        return false;
      }
    }
    await WidgetsBinding.instance.endOfFrame;
    _persist();
    return true;
  }

  Future<void> _goToSection(int i) async {
    setState(() {
      _index = i;
      _page = 0;
    });
    await _settle();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {});
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final sections = _sections;
    final t = _effectiveTheme;
    final current = (sections == null || sections.isEmpty) ? null : sections[_index];
    final chrome = t == ReadingTheme.night ? Shelf.walnutDeep : t.background;
    return Scaffold(
      backgroundColor: t.background,
      appBar: AppBar(
        backgroundColor: chrome,
        foregroundColor: t.ink,
        title: Text(
          current?.title ?? widget.book.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: foilSerif(size: 18, color: t.ink),
        ),
        actions: [
          if (sections != null && sections.length > 1)
            IconButton(tooltip: 'Contents', icon: const Icon(Icons.toc), onPressed: _showContents),
          IconButton(tooltip: 'Reading settings', icon: const Icon(Icons.tune), onPressed: _openSettings),
        ],
      ),
      body: _error != null
          ? _ReaderError(error: _error!)
          : sections == null
              ? const Center(child: CircularProgressIndicator(color: Shelf.foil))
              : sections.isEmpty
                  ? const _ReaderError(error: 'This EPUB has no readable chapters.')
                  : LayoutBuilder(
                      builder: (context, c) {
                        _viewportHeight = c.maxHeight;
                        return PageCurlView(
                          paperBack: t.paperBack,
                          onTurn: _turn,
                          child: Container(
                            color: t.background,
                            child: SingleChildScrollView(
                              key: ValueKey(_index),
                              controller: _scroll,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: _pad,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 680),
                                  child: HtmlWidget(
                                    current!.html,
                                    textStyle: GoogleFonts.tiroBangla(fontSize: _fontSize, height: 1.75, color: t.ink),
                                    customStylesBuilder: (e) {
                                      // Colours baked into the book would fight the chosen page colour.
                                      final style = e.attributes['style'] ?? '';
                                      if (!style.contains('color')) return null;
                                      final ink = t.ink.toARGB32().toRadixString(16).padLeft(8, '0').substring(2);
                                      return {'color': '#$ink', 'background-color': 'transparent'};
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
      bottomNavigationBar: sections == null || sections.isEmpty
          ? null
          : SafeArea(
              child: Container(
                height: 48,
                color: chrome,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous chapter',
                      color: t.ink,
                      onPressed: _index > 0 ? () => _goToSection(_index - 1) : null,
                      icon: const Icon(Icons.first_page),
                    ),
                    Expanded(
                      child: _PageCounter(
                        text: 'Chapter ${_index + 1} of ${sections.length}  ·  page ${_page + 1} of $_pageCount',
                        color: t.ink.withValues(alpha: .7),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next chapter',
                      color: t.ink,
                      onPressed: _index < sections.length - 1 ? () => _goToSection(_index + 1) : null,
                      icon: const Icon(Icons.last_page),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  void _showContents() {
    final sections = _sections!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .6,
        builder: (ctx, scroll) => ListView.builder(
          controller: scroll,
          itemCount: sections.length,
          itemBuilder: (ctx, i) => ListTile(
            selected: i == _index,
            selectedColor: Shelf.foil,
            title: Text(sections[i].title ?? 'Section ${i + 1}', maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () {
              Navigator.pop(ctx);
              _goToSection(i);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _relayout() async {
    final f = _fraction;
    await _settle();
    _jumpToFraction(f);
  }

  void _openSettings() {
    _showSettings(
      context,
      widget.prefs,
      extra: StatefulBuilder(
        builder: (ctx, setSheet) {
          void update(VoidCallback fn, {bool relayout = false}) {
            setState(fn);
            setSheet(() {});
            widget.prefs.fontSize = _fontSize;
            widget.prefs.theme = _theme.name;
            if (relayout) _relayout();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Text('Text size', style: Theme.of(ctx).textTheme.titleSmall),
              Row(
                children: [
                  const Icon(Icons.text_decrease, size: 18),
                  Expanded(
                    child: Slider(
                      value: _fontSize,
                      min: 14,
                      max: 30,
                      divisions: 8,
                      label: _fontSize.round().toString(),
                      onChanged: (v) => update(() => _fontSize = v, relayout: true),
                    ),
                  ),
                  const Icon(Icons.text_increase, size: 22),
                ],
              ),
              const SizedBox(height: 8),
              Text('Page colour', style: Theme.of(ctx).textTheme.titleSmall),
              if (_forced != ForcedPaper.off)
                Text(
                  'Forced page colour is on, so this choice waits until it is off.',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Shelf.parchmentDim),
                ),
              const SizedBox(height: 10),
              SegmentedButton<ReadingTheme>(
                segments: [for (final t in ReadingTheme.values) ButtonSegment(value: t, label: Text(t.label))],
                selected: {_theme},
                onSelectionChanged: _forced != ForcedPaper.off ? null : (s) => update(() => _theme = s.first),
              ),
              ForcedPaperControl(
                prefs: widget.prefs,
                onChanged: (f) => update(() => _forced = f),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReaderError extends StatelessWidget {
  const _ReaderError({required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image_outlined, size: 40, color: Shelf.parchmentDim),
            const SizedBox(height: 12),
            Text('This book could not be opened.', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text('$error', textAlign: TextAlign.center, style: const TextStyle(color: Shelf.parchmentDim)),
          ],
        ),
      ),
    );
  }
}
