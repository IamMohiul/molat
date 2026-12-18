import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/scope.dart';
import '../models/book.dart';
import '../theme.dart';
import 'spine.dart';

/// The book's real cover when the file had one, otherwise a cloth board with a foil title.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.width = 120});

  final Book book;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 1.45;
    final library = LibraryScope.read(context);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        boxShadow: const [BoxShadow(color: Color(0x99000000), offset: Offset(0, 6), blurRadius: 14)],
      ),
      clipBehavior: Clip.antiAlias,
      child: FutureBuilder<Uint8List?>(
        future: library.cover(book),
        initialData: library.cachedCover(book),
        builder: (context, snap) {
          final bytes = snap.data;
          if (bytes != null) {
            return Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
          }
          return ClothCover(book: book, width: width);
        },
      ),
    );
  }
}

class ClothCover extends StatelessWidget {
  const ClothCover({super.key, required this.book, required this.width});
  final Book book;
  final double width;

  @override
  Widget build(BuildContext context) {
    final writer = book.value(Facet.writer);
    return Container(
      color: SpineSize.cloth(book),
      padding: EdgeInsets.all(width * .07),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: Shelf.foil, width: 1)),
        padding: EdgeInsets.all(width * .07),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              book.title,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: foilSerif(size: width * .14, color: Shelf.foilBright),
            ),
            if (writer != null) ...[
              SizedBox(height: width * .06),
              Container(width: width * .25, height: 1, color: Shelf.foil),
              SizedBox(height: width * .06),
              Text(
                writer,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: foilSerif(size: width * .09),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
