import 'dart:io';

import 'package:baatighar/data/epub.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads metadata, reading order, toc and cover from an EPUB', () {
    final doc = EpubDoc.open(File('test/fixtures/sample.epub').readAsBytesSync());
    expect(doc.title, 'নমুনা বই');
    expect(doc.creators, ['পরীক্ষক লেখক']);
    expect(doc.publisher, 'নমুনা প্রকাশনী');
    expect(doc.language, 'bn');
    expect(doc.spine, ['OEBPS/text/ch1.xhtml', 'OEBPS/text/ch2.xhtml']);
    expect(doc.tocTitles['OEBPS/text/ch2.xhtml'], 'দ্বিতীয় অধ্যায়');
    expect(doc.coverBytes, isNotNull);
    final html = doc.sectionHtml('OEBPS/text/ch1.xhtml');
    expect(html, contains('data:image/png;base64,'));
    expect(html, isNot(contains('<body')));
    expect(doc.textLength, greaterThan(1000));
  });
}
