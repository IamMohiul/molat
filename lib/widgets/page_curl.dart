import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Turns pages like paper: the bottom-right corner lifts and folds over to the left.
///
/// [child] is the live page. When a turn starts, the widget photographs the current
/// page, asks [onTurn] to move to the next (or previous) page, photographs that,
/// and animates the fold between the two pictures. The live page shows again when
/// the turn settles.
class PageCurlView extends StatefulWidget {
  const PageCurlView({
    super.key,
    required this.child,
    required this.onTurn,
    required this.paperBack,
    this.enabled = true,
    this.pageRect,
  });

  final Widget child;

  /// Move to the next page (forward) or the previous one. Return false when there is none.
  /// The returned future must complete once the new page has been laid out.
  final Future<bool> Function(bool forward) onTurn;

  /// Colour of the back of the paper, seen on the folded flap.
  final Color paperBack;

  /// False while the page is zoomed, so drags pan instead of turning.
  final bool enabled;

  /// Where the printed page sits inside this view. Only that rectangle turns;
  /// margins around it stay put. Null means the whole view is the page.
  final Rect? pageRect;

  @override
  State<PageCurlView> createState() => PageCurlViewState();
}

class PageCurlViewState extends State<PageCurlView> with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late final AnimationController _anim = AnimationController(vsync: this);

  ui.Image? _under;

  /// A photo of the page being left, held over the live view while the next page is
  /// laid out underneath, so the next page never flashes before the curl starts.
  ui.Image? _cover;
  ui.Image? _sheet;
  bool _forward = true;
  bool _busy = false;
  bool _dragging = false;
  double _dragDx = 0;
  double _dragDy = 0;

  /// 0 = sheet lies flat, 1 = sheet fully turned over.
  double get _progress => _anim.value;

  @override
  void dispose() {
    _anim.dispose();
    _under?.dispose();
    _sheet?.dispose();
    super.dispose();
  }

  Future<ui.Image?> _capture() async {
    final ctx = _boundary.currentContext;
    if (ctx == null) return null;
    final ro = ctx.findRenderObject();
    if (ro is! RenderRepaintBoundary) return null;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ro.toImage(pixelRatio: dpr);
  }

  /// Prepares both pictures and swaps the live page. Returns false if there is no page that way.
  Future<bool> _prepare(bool forward) async {
    final a = await _capture();
    if (a == null || !mounted) {
      a?.dispose();
      return false;
    }
    // Cover the screen with page A before the live view changes underneath.
    setState(() => _cover = a);
    await WidgetsBinding.instance.endOfFrame;
    void uncover() {
      if (mounted) setState(() => _cover = null);
      a.dispose();
    }

    final ok = mounted && await widget.onTurn(forward);
    if (!ok || !mounted) {
      uncover();
      return false;
    }
    await WidgetsBinding.instance.endOfFrame;
    final b = await _capture();
    if (b == null || !mounted) {
      b?.dispose();
      uncover();
      return false;
    }
    _under?.dispose();
    _sheet?.dispose();
    // Forward: page A curls away revealing B. Backward: page B falls back over A.
    // The curl overlay takes over from the cover in the same frame.
    setState(() {
      _under = forward ? b : a;
      _sheet = forward ? a : b;
      _forward = forward;
      _cover = null;
    });
    return true;
  }

  void _finish() {
    setState(() {
      _under?.dispose();
      _sheet?.dispose();
      _under = null;
      _sheet = null;
      _busy = false;
    });
  }

  /// Turns a page with the full animation, as a tap does.
  Future<void> turn(bool forward) async {
    if (_busy || !widget.enabled) return;
    _busy = true;
    if (!await _prepare(forward)) {
      _busy = false;
      return;
    }
    _dragDx = 0;
    _dragDy = 0;
    _anim.value = forward ? 0 : 1;
    setState(() {});
    await _anim.animateTo(forward ? 1 : 0, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);
    if (mounted) _finish();
  }

  void _onDragStart(DragStartDetails d) {
    if (_busy || !widget.enabled) return;
    _dragging = true;
    _dragDx = 0;
    _dragDy = 0;
  }

  Future<void> _onDragUpdate(DragUpdateDetails d) async {
    if (!_dragging) return;
    _dragDx += d.delta.dx;
    _dragDy += d.delta.dy;
    if (!_busy) {
      if (_dragDx.abs() < 6) return;
      _busy = true;
      final forward = _dragDx < 0;
      if (!await _prepare(forward)) {
        _busy = false;
        _dragging = false;
        return;
      }
      _anim.value = forward ? 0 : 1;
      if (!_dragging) {
        // A quick flick ended before the pictures were ready: finish the turn it asked for.
        setState(() {});
        await _anim.animateTo(forward ? 1 : 0, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
        if (mounted) _finish();
        return;
      }
    }
    if (_under == null || !mounted) return;
    final w = context.size?.width ?? 1;
    // The corner follows the finger.
    final p = _forward ? (-_dragDx / (w * 1.4)) : 1 - (_dragDx / (w * 1.1));
    _anim.value = p.clamp(0.0, 1.0);
    setState(() {});
  }

  Future<void> _onDragEnd(DragEndDetails d) async {
    if (!_dragging) return;
    _dragging = false;
    if (_under == null) return;
    final v = d.velocity.pixelsPerSecond.dx;
    final bool complete;
    if (_forward) {
      complete = v < -500 || (v <= 500 && _progress > 0.25);
    } else {
      complete = v > 500 || (v >= -500 && _progress < 0.75);
    }
    final target = complete == _forward ? 1.0 : 0.0;
    await _anim.animateTo(target, duration: const Duration(milliseconds: 360), curve: Curves.easeOutCubic);
    if (!complete) {
      // Put the page we left back under the picture before uncovering the live view.
      await widget.onTurn(!_forward);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) _finish();
  }

  void _onTapUp(TapUpDetails d) {
    final w = context.size?.width ?? 1;
    final x = d.localPosition.dx;
    if (x > w * 0.65) {
      turn(true);
    } else if (x < w * 0.35) {
      turn(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final turning = _under != null && _sheet != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: widget.enabled ? _onTapUp : null,
      onHorizontalDragStart: widget.enabled ? _onDragStart : null,
      onHorizontalDragUpdate: widget.enabled ? _onDragUpdate : null,
      onHorizontalDragEnd: widget.enabled ? _onDragEnd : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(key: _boundary, child: widget.child),
          if (!turning && _cover != null) CustomPaint(painter: _CoverPainter(_cover!)),
          if (turning)
            AnimatedBuilder(
              animation: _anim,
              builder: (context, _) => CustomPaint(
                painter: CurlPainter(
                  under: _under!,
                  sheet: _sheet!,
                  progress: _progress,
                  lift: _dragDy,
                  paperBack: widget.paperBack,
                  pageRect: widget.pageRect,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Paints a captured page over the whole view.
class _CoverPainter extends CustomPainter {
  _CoverPainter(this.image);
  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.image != image;
}

@visibleForTesting
class CurlPainter extends CustomPainter {
  CurlPainter({
    required this.under,
    required this.sheet,
    required this.progress,
    required this.lift,
    required this.paperBack,
    this.pageRect,
  });

  final Rect? pageRect;
  final ui.Image under;
  final ui.Image sheet;
  final double progress;
  final double lift;
  final Color paperBack;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Offset.zero & size;
    final r = (pageRect ?? full).intersect(full);
    final w = r.width;
    final h = r.height;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    void drawImage(ui.Image img, [Paint? p]) => canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          full,
          p ?? paint,
        );
    void drawSheetIn(Path clip) {
      canvas.save();
      canvas.clipPath(clip);
      drawImage(sheet);
      canvas.restore();
    }

    drawImage(under);
    if (progress >= 0.999 || w <= 0 || h <= 0) return;
    final pageOutline = Path()..addRect(r);
    if (progress <= 0.001) {
      drawSheetIn(pageOutline);
      return;
    }

    // The corner being lifted starts at the page's bottom-right and travels past its left
    // edge, rising on the way so the fold runs diagonally like a real page.
    final corner = r.bottomRight;
    final rise = math.sin(progress * math.pi) * h * 0.11 - lift.clamp(-h * 0.3, h * 0.1) * 0.5;
    final p = Offset(r.right - progress * 2 * w, r.bottom - rise.clamp(0.0, h * 0.4));
    final toCorner = corner - p;
    final len = toCorner.distance;
    if (len < 0.5) {
      drawSheetIn(pageOutline);
      return;
    }
    final n = toCorner / len; // fold normal, pointing at the corner
    final m = (corner + p) / 2; // a point on the fold line
    double side(Offset x) => (x - m).dx * n.dx + (x - m).dy * n.dy;

    final page = [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft];
    final kept = _clip(page, side, keepNegative: true);
    final cut = _clip(page, side, keepNegative: false);
    final flap = [for (final x in cut) x - n * (2 * side(x))];

    // Shadow the turning page throws onto the page underneath, along the fold.
    if (cut.length >= 3) {
      canvas.save();
      canvas.clipPath(_path(cut));
      canvas.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.linear(m, m + n * math.min(48, len * 0.5), [
            const Color(0x66000000),
            const Color(0x00000000),
          ]),
      );
      canvas.restore();
    }

    // The part of the sheet still lying flat.
    if (kept.length >= 3) drawSheetIn(_path(kept));

    if (flap.length >= 3) {
      // The flap never reaches outside the page it belongs to.
      final flapPath = Path.combine(PathOperation.intersect, _path(flap), pageOutline);
      if (kept.length >= 3) {
        canvas.save();
        canvas.clipPath(_path(kept));
        canvas.drawPath(
          flapPath.shift(-n * 3),
          Paint()
            ..color = const Color(0x4D000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        canvas.restore();
      }
      // The back of the paper, with the printed side showing through as on thin book paper.
      canvas.save();
      canvas.clipPath(flapPath);
      canvas.drawRect(r, Paint()..color = paperBack);
      final r00 = 1 - 2 * n.dx * n.dx;
      final r01 = -2 * n.dx * n.dy;
      final r11 = 1 - 2 * n.dy * n.dy;
      final d = 2 * (m.dx * n.dx + m.dy * n.dy);
      canvas.transform(Float64List.fromList([
        r00, r01, 0, 0, //
        r01, r11, 0, 0,
        0, 0, 1, 0,
        d * n.dx, d * n.dy, 0, 1,
      ]));
      drawImage(sheet, Paint()..color = const Color(0x2E000000));
      canvas.restore();
      // A soft crease: darker at the fold, easing out across the flap.
      canvas.save();
      canvas.clipPath(flapPath);
      canvas.drawRect(
        r,
        Paint()
          ..shader = ui.Gradient.linear(m, m - n * math.min(len * 0.45, w * 0.45), [
            const Color(0x33000000),
            const Color(0x00000000),
          ]),
      );
      canvas.restore();
    }
  }

  static Path _path(List<Offset> pts) => Path()..addPolygon(pts, true);

  /// Keeps the part of a convex polygon on one side of the fold line.
  static List<Offset> _clip(List<Offset> poly, double Function(Offset) side, {required bool keepNegative}) {
    bool inside(Offset x) => keepNegative ? side(x) <= 0 : side(x) >= 0;
    final out = <Offset>[];
    for (var i = 0; i < poly.length; i++) {
      final a = poly[i];
      final b = poly[(i + 1) % poly.length];
      final ia = inside(a);
      final ib = inside(b);
      if (ia) out.add(a);
      if (ia != ib) {
        final sa = side(a);
        final sb = side(b);
        final t = sa / (sa - sb);
        out.add(Offset.lerp(a, b, t)!);
      }
    }
    return out;
  }

  @override
  bool shouldRepaint(CurlPainter old) =>
      old.progress != progress ||
      old.under != under ||
      old.sheet != sheet ||
      old.lift != lift ||
      old.pageRect != pageRect;
}
