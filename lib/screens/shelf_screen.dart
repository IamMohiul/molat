import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/folder_import.dart';
import '../data/library.dart';
import '../data/scope.dart';
import '../models/book.dart';
import '../theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/book_sheet.dart';
import '../widgets/shelf_row.dart';
import 'batch_import_screen.dart';
import 'book_form_screen.dart';

class ShelfScreen extends StatefulWidget {
  const ShelfScreen({super.key});

  @override
  State<ShelfScreen> createState() => _ShelfScreenState();
}

class _ShelfScreenState extends State<ShelfScreen> {
  String? _selectedId;
  bool _searching = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openBook(Book book) async {
    setState(() => _selectedId = book.id);
    // Let the spine slide out before the sheet rises over it.
    await Future<void>.delayed(const Duration(milliseconds: 140));
    if (!mounted) return;
    await showBookSheet(context, book);
    if (mounted) setState(() => _selectedId = null);
  }

  /// Files or a whole folder: the reader chooses.
  Future<void> _addBooks() async {
    if (!FolderImport.supported) return _addFiles();
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('Add books', style: foilSerif(size: 22)),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined, color: Shelf.foil),
              title: const Text('Choose files'),
              subtitle: const Text('Pick one or more PDF or EPUB files'),
              onTap: () => Navigator.pop(ctx, 'files'),
            ),
            ListTile(
              leading: const Icon(Icons.folder_open, color: Shelf.foil),
              title: const Text('Choose a folder'),
              subtitle: const Text('Adds every PDF and EPUB inside, sub-folders included'),
              onTap: () => Navigator.pop(ctx, 'folder'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'files') return _addFiles();
    if (choice == 'folder') return _addFolder();
  }

  Future<void> _addFolder() async {
    final library = LibraryScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final Uri? folder;
    try {
      folder = await FolderImport.pickFolder();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not open the folder picker: $e')));
      return;
    }
    if (folder == null || !mounted) return;
    final name = _folderName(folder);

    final status = ValueNotifier('Looking for books in $name…');
    _showProgress(status);
    final staged = <PendingImport>[];
    final duplicates = <String>{};
    var failed = 0;
    try {
      final found = await FolderImport.list(folder);
      for (final (i, book) in found.indexed) {
        if (!mounted) break;
        status.value = 'Copying ${i + 1} of ${found.length}\n${book.name}';
        try {
          final p = await library.stageFromFolder(book);
          if (library.hasFile(book.name)) duplicates.add(p.id);
          staged.add(p);
        } catch (_) {
          failed++;
        }
      }
    } catch (e) {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
      messenger.showSnackBar(SnackBar(content: Text('Could not read that folder: $e')));
      return;
    }
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
    if (!mounted) return;
    if (staged.isEmpty) {
      messenger.showSnackBar(SnackBar(
        content: Text(failed > 0 ? 'None of the books in $name could be read.' : 'No PDF or EPUB files in $name.'),
      ));
      return;
    }
    final added = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => BatchImportScreen(folderName: name, books: staged, alreadyOnShelf: duplicates),
      ),
    );
    if (added != null && added > 0) {
      messenger.showSnackBar(SnackBar(
        content: Text(
          [
            added == 1 ? '1 book is on the shelf.' : '$added books are on the shelf.',
            if (failed > 0) '$failed could not be read.',
          ].join(' '),
        ),
      ));
    }
  }

  static String _folderName(Uri folder) {
    final last = Uri.decodeComponent(folder.pathSegments.isEmpty ? '' : folder.pathSegments.last);
    final name = last.split(RegExp(r'[/:]')).where((s) => s.isNotEmpty).lastOrNull;
    return name ?? 'Folder';
  }

  void _showProgress(ValueNotifier<String> status) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(color: Shelf.foil, strokeWidth: 3)),
              const SizedBox(width: 18),
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: status,
                  builder: (_, value, _) => Text(value, maxLines: 3, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addFiles() async {
    final library = LibraryScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final List<PlatformFile> files;
    try {
      files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['pdf', 'epub']);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not open the file picker: $e')));
      return;
    }
    for (final file in files) {
      if (!mounted) return;
      final ext = (file.extension ?? '').toLowerCase();
      if (ext != 'pdf' && ext != 'epub') {
        messenger.showSnackBar(SnackBar(content: Text('${file.name} is not a PDF or EPUB, so it was skipped.')));
        continue;
      }
      final pending = await _withProgress(library.stage(file), file.name);
      if (pending == null || !mounted) continue;
      final added = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => BookFormScreen.add(pending: pending)),
      );
      if (added == true) {
        messenger.showSnackBar(SnackBar(content: Text('On the shelf: ${library.byId(pending.id)?.title ?? file.name}')));
      }
    }
  }

  Future<T?> _withProgress<T>(Future<T> work, String name) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(color: Shelf.foil, strokeWidth: 3)),
              const SizedBox(width: 18),
              Expanded(child: Text('Copying $name to your library…')),
            ],
          ),
        ),
      ),
    );
    try {
      return await work;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name could not be added: $e')));
      }
      return null;
    } finally {
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _toggleSearch(Library library) {
    setState(() => _searching = !_searching);
    if (!_searching) {
      _search.clear();
      library.setQuery('');
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = LibraryScope.of(context);
    final shelves = library.shelves;
    final filter = library.filter;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _search,
                autofocus: true,
                onChanged: library.setQuery,
                style: Theme.of(context).textTheme.titleMedium,
                decoration: const InputDecoration(
                  hintText: 'Search title, writer, genre…',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              )
            : const Text('মলাট'),
        actions: [
          IconButton(
            tooltip: _searching ? 'Close search' : 'Search',
            icon: Icon(_searching ? Icons.close : Icons.search),
            onPressed: () => _toggleSearch(library),
          ),
          PopupMenuButton<SortOrder>(
            tooltip: 'Sort books',
            icon: const Icon(Icons.sort),
            initialValue: library.sort,
            onSelected: library.setSort,
            itemBuilder: (_) => [
              for (final s in SortOrder.values) CheckedPopupMenuItem(value: s, checked: s == library.sort, child: Text(s.label)),
            ],
          ),
        ],
      ),
      floatingActionButton: library.isEmpty
          ? null
          : FloatingActionButton(tooltip: 'Add books', onPressed: _addBooks, child: const Icon(Icons.add)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!library.isEmpty) _GroupingBar(library: library),
          if (filter != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: InputChip(
                  label: Text('${filter.facet.label}: ${filter.value}'),
                  onDeleted: library.clearFilter,
                  deleteButtonTooltipMessage: 'Show all books',
                  side: const BorderSide(color: Shelf.foil),
                  labelStyle: const TextStyle(color: Shelf.foil),
                  deleteIconColor: Shelf.foil,
                ),
              ),
            ),
          Expanded(
            child: library.isEmpty
                ? _EmptyShelf(onAdd: _addBooks)
                : shelves.isEmpty
                    ? _NoMatches(onClear: () {
                        library.clearFilter();
                        _search.clear();
                        library.setQuery('');
                      })
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 110),
                        itemCount: shelves.length,
                        itemBuilder: (context, i) {
                          final g = shelves[i];
                          final facet = library.groupBy;
                          return ShelfRow(
                            group: g,
                            selectedId: _selectedId,
                            onSpineTap: _openBook,
                            onLabelTap: facet == null || filter != null ? null : () => library.setFilter(facet, g.facetValue),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _GroupingBar extends StatelessWidget {
  const _GroupingBar({required this.library});
  final Library library;

  @override
  Widget build(BuildContext context) {
    final options = <(String, Facet?)>[
      ('All', null),
      for (final f in Facet.values) (f.label, f),
    ];
    return Container(
      color: Shelf.walnutDeep,
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          for (final (label, facet) in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _GroupPill(
                label: label,
                selected: library.groupBy == facet,
                onTap: () => library.setGroupBy(facet),
              ),
            ),
        ],
      ),
    );
  }
}

/// Grouping choice: a foil pill when chosen, an outlined one otherwise.
class _GroupPill extends StatelessWidget {
  const _GroupPill({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Shelf.foil : Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: selected ? Shelf.foil : Shelf.rule)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: selected ? Shelf.walnutDeep : Shelf.parchmentDim,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyShelf extends StatelessWidget {
  const _EmptyShelf({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The invitation stands on the bare board, where the first book will go.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text('Your shelf is empty', textAlign: TextAlign.center, style: foilSerif(size: 30)),
              ),
              const SizedBox(height: 12),
              const ShelfBoard(),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Add a PDF or EPUB once and it stays here. No more digging through the file manager.',
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(color: Shelf.parchmentDim),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(200, 54)),
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add your first book'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches({required this.onClear});
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('No books here', style: foilSerif(size: 22)),
          const SizedBox(height: 8),
          Text('Nothing matches this search or filter.', style: TextStyle(color: Shelf.parchmentDim)),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onClear, child: const Text('Show all books')),
        ],
      ),
    );
  }
}
