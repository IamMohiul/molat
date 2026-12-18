import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../models/book.dart';
import '../theme.dart';
import 'spine.dart';

const _gap = 4.0;
const _sidePad = 14.0;

/// One labelled shelf. Spines that do not fit on one board continue on the next.
class ShelfRow extends StatelessWidget {
  const ShelfRow({super.key, required this.group, required this.selectedId, required this.onSpineTap, this.onLabelTap});

  final ShelfGroup group;
  final String? selectedId;
  final void Function(Book) onSpineTap;
  final VoidCallback? onLabelTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onLabelTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_sidePad + 2, 6, _sidePad, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: Text(group.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: foilSerif(size: 20)),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    group.books.length == 1 ? '1 book' : '${group.books.length} books',
                    style: text.labelMedium?.copyWith(color: Shelf.parchmentDim),
                  ),
                ],
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, c) {
              final runs = _pack(group.books, c.maxWidth - _sidePad * 2);
              return Column(
                children: [
                  for (final (i, run) in runs.indexed) ...[
                    if (i > 0) const SizedBox(height: 18),
                    SizedBox(
                      height: SpineSize.maxHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: _sidePad),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final b in run) ...[
                              Spine(book: b, selected: b.id == selectedId, onTap: () => onSpineTap(b)),
                              const SizedBox(width: _gap),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const ShelfBoard(),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  static List<List<Book>> _pack(List<Book> books, double width) {
    final runs = <List<Book>>[[]];
    var used = 0.0;
    for (final b in books) {
      final w = SpineSize.width(b) + _gap;
      if (used + w > width && runs.last.isNotEmpty) {
        runs.add([]);
        used = 0;
      }
      runs.last.add(b);
      used += w;
    }
    return runs;
  }
}

/// A walnut board with a lit front lip and a shadow cast onto the wall below.
class ShelfBoard extends StatelessWidget {
  const ShelfBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 16,
      decoration: const BoxDecoration(
        color: Shelf.board,
        border: Border(top: BorderSide(color: Shelf.boardLip, width: 3)),
        boxShadow: [BoxShadow(color: Color(0x99000000), offset: Offset(0, 7), blurRadius: 10)],
      ),
    );
  }
}
