import 'package:material_ui/material_ui.dart';

import '../data/scope.dart';
import '../models/book.dart';
import '../screens/book_form_screen.dart';
import '../screens/reader_screen.dart';
import '../theme.dart';
import 'book_cover.dart';

/// What the reader sees when a book is taken off the shelf.
Future<void> showBookSheet(BuildContext context, Book book) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BookSheet(bookId: book.id),
  );
}

class _BookSheet extends StatelessWidget {
  const _BookSheet({required this.bookId});
  final String bookId;

  @override
  Widget build(BuildContext context) {
    final library = LibraryScope.of(context);
    final book = library.byId(bookId);
    if (book == null) return const SizedBox(height: 120);
    final text = Theme.of(context).textTheme;
    final writer = book.value(Facet.writer);
    final details = <(String, String)>[
      for (final f in [Facet.genre, Facet.publisher, Facet.language, Facet.translator, Facet.series])
        if (book.value(f) != null) (f.label, book.value(f)!),
      if (book.year != null) ('Year', book.year!),
      (
        'File',
        [book.format.name.toUpperCase(), if (book.pageCount != null) '${book.pageCount} ${book.format == BookFormat.pdf ? 'pages' : 'pages (approx.)'}'].join(' · '),
      ),
    ];
    final started = book.progress > 0.005;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookCover(book: book, width: 124),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title, style: foilSerif(size: 22, color: Shelf.parchment)),
                    if (writer != null) ...[
                      const SizedBox(height: 4),
                      Text(writer, style: text.titleSmall?.copyWith(color: Shelf.foil)),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      started ? 'Read ${(book.progress * 100).round()}%' : 'Not started',
                      style: text.labelMedium?.copyWith(color: Shelf.parchmentDim),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: book.progress,
                        minHeight: 4,
                        color: Shelf.foil,
                        backgroundColor: Shelf.rule,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          for (final (label, value) in details)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 96,
                    child: Text(label, style: text.bodyMedium?.copyWith(color: Shelf.parchmentDim)),
                  ),
                  Expanded(child: Text(value, style: text.bodyMedium)),
                ],
              ),
            ),
          if (book.notes != null) ...[
            const SizedBox(height: 10),
            Text(book.notes!, style: text.bodyMedium?.copyWith(color: Shelf.parchmentDim)),
          ],
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  icon: const Icon(Icons.auto_stories_outlined),
                  label: Text(started ? 'Continue reading' : 'Read'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(book: book)));
                  },
                ),
              ),
              const SizedBox(width: 10),
              IconButton.outlined(
                tooltip: 'Edit details',
                icon: const Icon(Icons.edit_outlined),
                style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => BookFormScreen.edit(book: book)));
                },
              ),
              const SizedBox(width: 6),
              IconButton.outlined(
                tooltip: 'Remove from shelf',
                icon: const Icon(Icons.delete_outline),
                style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
                onPressed: () => _confirmRemove(context, book),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context, Book book) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove this book?'),
        content: Text('"${book.title}" and the app\'s copy of its file will be deleted. Your original file is not touched.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Shelf.danger),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final library = LibraryScope.read(context);
    Navigator.of(context).pop();
    await library.removeBook(book);
  }
}
