import 'package:material_ui/material_ui.dart';

import '../models/book.dart';
import '../theme.dart';

/// Spine geometry. Width follows page count so a thick book looks thick.
abstract final class SpineSize {
  static const maxHeight = 168.0;

  static double width(Book b) {
    final p = b.pageCount;
    if (p == null) return 32;
    return (22 + p * 0.08).clamp(28.0, 60.0);
  }

  static double height(Book b) => 128 + (b.seed % 5) * 9.0;

  static Color cloth(Book b) => Shelf.cloth[b.seed % Shelf.cloth.length];
}

class Spine extends StatelessWidget {
  const Spine({super.key, required this.book, required this.selected, required this.onTap});

  final Book book;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final w = SpineSize.width(book);
    final h = SpineSize.height(book);
    final cloth = SpineSize.cloth(book);
    final titleSize = (w * 0.46).clamp(13.0, 16.0);
    final writer = book.value(Facet.writer);

    return Semantics(
      button: true,
      selected: selected,
      label: [book.title, ?writer].join(', '),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedSlide(
          // Taken down: the book rises a third of its height out of the row.
          offset: selected ? const Offset(0, -0.32) : Offset.zero,
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: cloth,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(3), bottom: Radius.circular(1)),
              // A cloth spine is rounded: darker at both edges, lit along the middle.
              gradient: LinearGradient(
                colors: [
                  Color.lerp(cloth, Colors.black, .35)!,
                  Color.lerp(cloth, Colors.white, .06)!,
                  cloth,
                  Color.lerp(cloth, Colors.black, .4)!,
                ],
                stops: const [0, .35, .65, 1],
              ),
              boxShadow: selected
                  ? const [BoxShadow(color: Color(0x99000000), offset: Offset(0, 14), blurRadius: 18)]
                  : null,
            ),
            child: Column(
              children: [
                const SizedBox(height: 9),
                _FoilBands(width: w),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: Center(
                        child: Text(
                          book.title,
                          maxLines: w >= 34 ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: foilSerif(size: titleSize, color: Shelf.foilBright),
                        ),
                      ),
                    ),
                  ),
                ),
                _ProgressBand(width: w, progress: book.progress),
                const SizedBox(height: 7),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FoilBands extends StatelessWidget {
  const _FoilBands({required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    final line = Container(width: width - 8, height: 1.2, color: Shelf.foil);
    return Column(children: [line, const SizedBox(height: 3), line]);
  }
}

/// The foot band fills with foil as the book is read.
class _ProgressBand extends StatelessWidget {
  const _ProgressBand({required this.width, required this.progress});
  final double width;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final inner = width - 8;
    return Container(
      width: inner,
      height: 6,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(border: Border.all(color: Shelf.foil, width: 1)),
      child: FractionallySizedBox(
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(color: Shelf.foil),
      ),
    );
  }
}
