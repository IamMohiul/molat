import 'dart:ui' as ui;

import 'package:baatighar/widgets/page_curl.dart';
import 'package:baatighar/widgets/reader_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _view = Size(360, 640);
final _pageRect = Rect.fromCenter(center: const Offset(180, 320), width: 340, height: 460);

/// A PDF-like screen: dark margins around a white page with lines of "text".
Future<ui.Image> _screen(String label, Color ink) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(Offset.zero & _view, Paint()..color = const Color(0xFF1F1510));
  c.drawRect(_pageRect, Paint()..color = const Color(0xFFFFFFFF));
  final line = Paint()..color = ink;
  for (var y = _pageRect.top + 30; y < _pageRect.bottom - 30; y += 20) {
    c.drawRect(Rect.fromLTWH(_pageRect.left + 24, y, _pageRect.width - 48, 7), line);
  }
  return rec.endRecording().toImage(_view.width.toInt(), _view.height.toInt());
}

void main() {
  for (final p in [0.3, 0.6]) {
    testWidgets('page curl stays inside the page at $p', (tester) async {
      tester.view.physicalSize = _view;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late ui.Image a, b;
      await tester.runAsync(() async {
        a = await _screen('a', const Color(0xFF000000));
        b = await _screen('b', const Color(0xFF8A6A2A));
      });
      await tester.pumpWidget(RepaintBoundary(
        child: CustomPaint(
          size: _view,
          painter: CurlPainter(
            under: b,
            sheet: a,
            progress: p,
            lift: 0,
            paperBack: const Color(0xFFF7F5F0),
            pageRect: _pageRect,
          ),
        ),
      ));
      await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('goldens/curl_$p.png'));
    });
  }

  testWidgets('forced page colours', (tester) async {
    tester.view.physicalSize = const Size(540, 240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget page(ForcedPaper f) {
      final content = Container(
        width: 160,
        height: 200,
        color: const Color(0xFFFFFFFF),
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          for (var i = 0; i < 6; i++) Container(height: 8, margin: const EdgeInsets.only(bottom: 14), color: const Color(0xFF000000)),
          Container(height: 30, color: const Color(0xFF2E7BD6)),
        ]),
      );
      final filter = f.filter;
      return Padding(
        padding: const EdgeInsets.all(10),
        child: filter == null ? content : ColorFiltered(colorFilter: filter, child: content),
      );
    }

    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        child: Container(
          color: const Color(0xFF1F1510),
          child: Row(children: [for (final f in ForcedPaper.values) page(f)]),
        ),
      ),
    ));
    await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile('goldens/forced_paper.png'));
  });
}
