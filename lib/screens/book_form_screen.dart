import 'package:material_ui/material_ui.dart';

import '../data/importer.dart';
import '../data/library.dart';
import '../data/scope.dart';
import '../models/book.dart';
import '../theme.dart';
import '../widgets/suggest_field.dart';

const _facetIcons = {
  Facet.writer: Icons.person_outline,
  Facet.genre: Icons.category_outlined,
  Facet.publisher: Icons.storefront_outlined,
  Facet.language: Icons.language,
  Facet.translator: Icons.translate,
  Facet.series: Icons.collections_bookmark_outlined,
};

/// Details for a new or existing book. Every field is optional.
class BookFormScreen extends StatefulWidget {
  const BookFormScreen.add({super.key, required PendingImport this.pending})
      : book = null,
        draft = null;
  const BookFormScreen.edit({super.key, required Book this.book})
      : pending = null,
        draft = null;

  /// Edits the details of one book in a folder import. Nothing is saved to the library:
  /// the screen pops with the edited [BookDraft], or null when the reader backs out.
  const BookFormScreen.draft({super.key, required PendingImport this.pending, required BookDraft this.draft})
      : book = null;

  final PendingImport? pending;
  final Book? book;
  final BookDraft? draft;

  bool get isDraft => draft != null;
  bool get isNew => pending != null && !isDraft;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  late final TextEditingController _title;
  late final Map<Facet, TextEditingController> _meta;
  late final TextEditingController _year;
  late final TextEditingController _notes;
  bool _saving = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    final p = widget.pending;
    final d = widget.draft;
    _title = TextEditingController(text: d?.title ?? b?.title ?? p?.info.title ?? titleFromFileName(p!.fileName));
    _meta = {
      for (final f in Facet.values)
        f: TextEditingController(
          text: d?.meta[f] ??
              b?.value(f) ??
              switch (f) {
                Facet.writer => p?.info.writer,
                Facet.publisher => p?.info.publisher,
                Facet.language => p?.info.language,
                _ => null,
              } ??
              '',
        ),
    };
    _year = TextEditingController(text: d?.year ?? b?.year ?? '');
    _notes = TextEditingController(text: d?.notes ?? b?.notes ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    for (final c in _meta.values) {
      c.dispose();
    }
    _year.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final meta = {for (final e in _meta.entries) e.key: e.value.text};
    if (widget.isDraft) {
      Navigator.of(context).pop(BookDraft(title: _title.text, meta: meta, year: _year.text, notes: _notes.text));
      return;
    }
    setState(() => _saving = true);
    final library = LibraryScope.read(context);
    if (widget.isNew) {
      await library.addBook(widget.pending!, title: _title.text, meta: meta, year: _year.text, notes: _notes.text);
    } else {
      await library.updateBook(widget.book!, title: _title.text, meta: meta, year: _year.text, notes: _notes.text);
    }
    _done = true;
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<bool> _confirmDiscard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave this book off the shelf?'),
        content: const Text('The file will not be added. You can add it again any time.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep editing')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Discard')),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryScope.of(context);
    final text = Theme.of(context).textTheme;
    final p = widget.pending;

    return PopScope(
      canPop: !widget.isNew || _done,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard()) {
          await library.discard(p!);
          _done = true;
          if (context.mounted) Navigator.of(context).pop(false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isNew ? 'Add to shelf' : (widget.isDraft ? 'Book details' : 'Edit details')),
          titleTextStyle: text.titleLarge,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            if (p != null) ...[
              _FileSummary(pending: p),
              const SizedBox(height: 20),
            ],
            Text(
              'Everything here is optional. Anything you type once is offered again for the next book.',
              style: text.bodyMedium?.copyWith(color: Shelf.parchmentDim),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _title,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Title', prefixIcon: Icon(Icons.menu_book_outlined)),
            ),
            for (final f in Facet.values) ...[
              const SizedBox(height: 14),
              SuggestField(
                label: f.label,
                icon: _facetIcons[f],
                controller: _meta[f]!,
                options: library.values(f),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _year,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Year', prefixIcon: Icon(Icons.event_outlined)),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Notes', alignLabelWithHint: true),
            ),
            const SizedBox(height: 26),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: _saving ? null : _save,
              child: Text(widget.isNew ? 'Put on shelf' : (widget.isDraft ? 'Done' : 'Save changes')),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileSummary extends StatelessWidget {
  const _FileSummary({required this.pending});
  final PendingImport pending;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cover = pending.info.coverPng;
    final pages = pending.info.pageCount;
    return Row(
      children: [
        Container(
          width: 64,
          height: 92,
          decoration: BoxDecoration(
            color: Shelf.cloth[2],
            borderRadius: BorderRadius.circular(3),
            boxShadow: const [BoxShadow(color: Color(0x80000000), offset: Offset(0, 4), blurRadius: 8)],
          ),
          clipBehavior: Clip.antiAlias,
          child: cover != null
              ? Image.memory(cover, fit: BoxFit.cover)
              : Center(child: Text(pending.format.name.toUpperCase(), style: foilSerif(size: 13))),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pending.fileName, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.titleSmall),
              const SizedBox(height: 4),
              Text(
                [
                  pending.format.name.toUpperCase(),
                  if (pages != null) '$pages ${pending.format == BookFormat.pdf ? 'pages' : 'pages (approx.)'}',
                ].join(' · '),
                style: text.bodySmall?.copyWith(color: Shelf.parchmentDim),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
