import 'package:baatighar/models/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('book round-trips through JSON', () {
    final b = Book(
      id: 'abc',
      format: BookFormat.epub,
      title: 'পথের পাঁচালী',
      fileName: 'pather.epub',
      addedAt: DateTime(2026, 12, 1),
      meta: {Facet.writer: 'বিভূতিভূষণ বন্দ্যোপাধ্যায়', Facet.language: 'Bengali'},
      pageCount: 240,
      progress: .25,
      position: 3,
    );
    final c = Book.fromJson(b.toJson());
    expect(c.title, b.title);
    expect(c.value(Facet.writer), 'বিভূতিভূষণ বন্দ্যোপাধ্যায়');
    expect(c.value(Facet.genre), isNull);
    expect(c.format, BookFormat.epub);
    expect(c.progress, .25);
    expect(c.position, 3);
  });
}
