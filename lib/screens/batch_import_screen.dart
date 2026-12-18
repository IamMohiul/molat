import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../data/scope.dart';
import '../models/book.dart';
import '../theme.dart';
import '../widgets/suggest_field.dart';
import 'book_form_screen.dart';

/// Reviews the books found in a folder before they go on the shelf. Each book can be
/// edited, left out, or simply put on the shelf as it is and edited later.
class BatchImportScreen extends StatefulWidget {
  const BatchImportScreen({super.key, required this.folderName, required this.books, required this.alreadyOnShelf});

  final String folderName;
  final List<PendingImport> books;

  /// Ids of staged books whose file name is already on the shelf; left unticked to start.
  final Set<String> alreadyOnShelf;

  @override
  State<BatchImportScreen> createState() => _BatchImportScreenState();
}

class _BatchImportScreenState extends State<BatchImportScreen> {
  static const _sharedFacets = [Facet.writer, Facet.genre, Facet.publisher, Facet.language];

  late final Map<String, BookDraft> _drafts = {for (final p in widget.books) p.id: BookDraft.fromImport(p)};
  late final Set<String> _included = {
    for (final p in widget.books)
      if (!widget.alreadyOnShelf.contains(p.id)) p.id,
  };
  final Map<Facet, TextEditingController> _shared = {for (final f in _sharedFacets) f: TextEditingController()};
  bool _saving = false;
  bool _done = false;

  @override
  void dispose() {
    for (final c in _shared.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _edit(PendingImport p) async {
    final edited = await Navigator.of(context).push<BookDraft>(
      MaterialPageRoute(builder: (_) => BookFormScreen.draft(pending: p, draft: _drafts[p.id]!)),
    );
    if (edited != null && mounted) {
      setState(() {
        _drafts[p.id] = edited;
        _included.add(p.id);
      });
    }
  }

  /// A book's own details win; the shared fields fill whatever it left empty.
  BookDraft _finalDraft(String id) {
    final d = _drafts[id]!;
    final meta = Map<Facet, String>.of(d.meta);
    for (final e in _shared.entries) {
      final v = e.value.text.trim();
      if (v.isNotEmpty && (meta[e.key]?.trim() ?? '').isEmpty) meta[e.key] = v;
    }
    return BookDraft(title: d.title, meta: meta, year: d.year, notes: d.notes);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final library = LibraryScope.read(context);
    final keep = [for (final p in widget.books) if (_included.contains(p.id)) (p, _finalDraft(p.id))];
    final drop = [for (final p in widget.books) if (!_included.contains(p.id)) p];
    await library.addBooks(keep);
    for (final p in drop) {
      await library.discard(p);
    }
    _done = true;
    if (mounted) Navigator.of(context).pop(keep.length);
  }

  Future<void> _discardAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave these books off the shelf?'),
        content: Text('None of the ${widget.books.length} books will be added. You can add the folder again any time.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep reviewing')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Discard')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final library = LibraryScope.read(context);
    for (final p in widget.books) {
      await library.discard(p);
    }
    _done = true;
    if (mounted) Navigator.of(context).pop(0);
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryScope.of(context);
    final text = Theme.of(context).textTheme;
    final total = widget.books.length;
    final chosen = _included.length;
    final allChosen = chosen == total;

    return PopScope(
      canPop: _done,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _discardAll();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.folderName, maxLines: 1, overflow: TextOverflow.ellipsis),
          titleTextStyle: text.titleLarge,
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                '${total == 1 ? '1 book' : '$total books'} found. Tap a book to fill in its details, '
                'or put them all on the shelf now and edit them later from the shelf.',
                style: text.bodyMedium?.copyWith(color: Shelf.parchmentDim),
              ),
            ),
            ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              iconColor: Shelf.foil,
              textColor: Shelf.foil,
              title: Text('Same for every book', style: foilSerif(size: 19, color: Shelf.parchment)),
              subtitle: Text(
                'Optional. Fills these on every book where they are empty.',
                style: text.bodySmall?.copyWith(color: Shelf.parchmentDim),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [
                for (final f in _sharedFacets) ...[
                  SuggestField(label: f.label, controller: _shared[f]!, options: library.values(f)),
                  const SizedBox(height: 12),
                ],
              ],
            ),
            const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text('$chosen of $total selected', style: text.titleSmall?.copyWith(color: Shelf.parchmentDim)),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      if (allChosen) {
                        _included.clear();
                      } else {
                        _included.addAll(widget.books.map((p) => p.id));
                      }
                    }),
                    child: Text(allChosen ? 'Select none' : 'Select all'),
                  ),
                ],
              ),
            ),
            for (final p in widget.books) _row(p, text),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              onPressed: _saving || chosen == 0 ? null : _save,
              child: Text(chosen == 1 ? 'Put 1 book on shelf' : 'Put $chosen books on shelf'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(PendingImport p, TextTheme text) {
    final d = _drafts[p.id]!;
    final writer = d.meta[Facet.writer]?.trim();
    final duplicate = widget.alreadyOnShelf.contains(p.id);
    final cover = p.info.coverPng;
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      onTap: () => _edit(p),
      leading: Container(
        width: 40,
        height: 58,
        decoration: BoxDecoration(
          color: Shelf.cloth[p.id.hashCode.abs() % Shelf.cloth.length],
          borderRadius: BorderRadius.circular(2),
        ),
        clipBehavior: Clip.antiAlias,
        child: cover != null
            ? Image.memory(cover, fit: BoxFit.cover, cacheWidth: 120)
            : Center(child: Text(p.format.name.toUpperCase(), style: foilSerif(size: 10))),
      ),
      title: Text(d.title.isEmpty ? p.fileName : d.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        duplicate
            ? 'Already on your shelf'
            : [
                if (writer != null && writer.isNotEmpty) writer,
                p.format.name.toUpperCase(),
                if (p.info.pageCount != null) '${p.info.pageCount} pages',
              ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: text.bodySmall?.copyWith(color: duplicate ? Shelf.danger : Shelf.parchmentDim),
      ),
      trailing: Checkbox(
        value: _included.contains(p.id),
        onChanged: (v) => setState(() => v == true ? _included.add(p.id) : _included.remove(p.id)),
      ),
    );
  }
}
