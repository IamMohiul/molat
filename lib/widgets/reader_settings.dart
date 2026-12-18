import 'package:material_ui/material_ui.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';

/// Forces every book onto one page colour, whatever colour the file itself uses.
enum ForcedPaper {
  off('Off', null, null),
  dark('Dark', Color(0xFF241A14), Color(0xFFE6DCC8)),
  vintage('Vintage', Color(0xFFEFE1C2), Color(0xFF3B2A1E));

  const ForcedPaper(this.label, this.paper, this.ink);
  final String label;

  /// What white paper becomes.
  final Color? paper;

  /// What black ink becomes.
  final Color? ink;

  /// Maps each pixel's lightness onto the ink-to-paper range, so a white page becomes
  /// [paper] and black text becomes [ink]. Pictures keep their light and shade, not their colour.
  ColorFilter? get filter {
    final p = paper;
    final i = ink;
    if (p == null || i == null) return null;
    List<double> row(double pc, double ic) {
      final k = pc - ic; // both 0..1
      return [k * 0.2126, k * 0.7152, k * 0.0722, 0, ic * 255];
    }

    return ColorFilter.matrix([
      ...row(p.r, i.r),
      ...row(p.g, i.g),
      ...row(p.b, i.b),
      0, 0, 0, 1, 0,
    ]);
  }
}

/// Reading preferences shared by the PDF and EPUB readers.
class ReaderPrefs {
  ReaderPrefs._(this._prefs);
  final SharedPreferences _prefs;

  static Future<ReaderPrefs> load() async => ReaderPrefs._(await SharedPreferences.getInstance());

  /// Reading-mode brightness: when on, the reader sets its own screen brightness.
  bool get brightnessOn => _prefs.getBool('reader.brightnessOn') ?? false;
  set brightnessOn(bool v) => _prefs.setBool('reader.brightnessOn', v);

  /// 0.01..1.0
  double get brightness => _prefs.getDouble('reader.brightness') ?? 0.4;
  set brightness(double v) => _prefs.setDouble('reader.brightness', v);

  double get fontSize => _prefs.getDouble('reader.fontSize') ?? 19;
  set fontSize(double v) => _prefs.setDouble('reader.fontSize', v);

  ForcedPaper get forcedPaper => ForcedPaper.values.asNameMap()[_prefs.getString('reader.forcedPaper')] ?? ForcedPaper.off;
  set forcedPaper(ForcedPaper v) => _prefs.setString('reader.forcedPaper', v.name);

  String? get theme => _prefs.getString('reader.theme');
  set theme(String? v) => v == null ? _prefs.remove('reader.theme') : _prefs.setString('reader.theme', v);

  /// Applies the reading-mode brightness, or hands control back to the system.
  Future<void> applyBrightness() async {
    try {
      if (brightnessOn) {
        await ScreenBrightness.instance.setApplicationScreenBrightness(brightness.clamp(0.01, 1.0));
      } else {
        await ScreenBrightness.instance.resetApplicationScreenBrightness();
      }
    } catch (_) {
      // Platforms without brightness control simply keep the system level.
    }
  }

  static Future<void> resetBrightness() async {
    try {
      await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {}
  }
}

/// The brightness block of the reading settings sheet: a switch, then a % slider.
class BrightnessControl extends StatefulWidget {
  const BrightnessControl({super.key, required this.prefs});
  final ReaderPrefs prefs;

  @override
  State<BrightnessControl> createState() => _BrightnessControlState();
}

class _BrightnessControlState extends State<BrightnessControl> {
  late bool _on = widget.prefs.brightnessOn;
  late double _value = widget.prefs.brightness;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = (_value * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Reading brightness', style: text.titleSmall),
          subtitle: Text(
            _on ? 'Set by the reader while a book is open' : 'Following the phone\'s brightness',
            style: text.bodySmall?.copyWith(color: Shelf.parchmentDim),
          ),
          value: _on,
          onChanged: (v) {
            setState(() => _on = v);
            widget.prefs.brightnessOn = v;
            widget.prefs.applyBrightness();
          },
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _on ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          secondChild: const SizedBox(width: double.infinity),
          firstChild: Row(
            children: [
              const Icon(Icons.brightness_low, size: 20, color: Shelf.parchmentDim),
              Expanded(
                child: Slider(
                  value: _value,
                  min: 0.01,
                  max: 1,
                  divisions: 99,
                  label: '$percent%',
                  onChanged: (v) {
                    setState(() => _value = v);
                    widget.prefs.brightness = v;
                    widget.prefs.applyBrightness();
                  },
                ),
              ),
              const Icon(Icons.brightness_high, size: 22, color: Shelf.parchmentDim),
              SizedBox(
                width: 52,
                child: Text(
                  '$percent%',
                  textAlign: TextAlign.end,
                  style: text.titleSmall?.copyWith(
                    color: Shelf.foil,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Force page colour": open every PDF and EPUB in dark or vintage paper.
class ForcedPaperControl extends StatefulWidget {
  const ForcedPaperControl({super.key, required this.prefs, required this.onChanged});
  final ReaderPrefs prefs;
  final ValueChanged<ForcedPaper> onChanged;

  @override
  State<ForcedPaperControl> createState() => _ForcedPaperControlState();
}

class _ForcedPaperControlState extends State<ForcedPaperControl> {
  late ForcedPaper _value = widget.prefs.forcedPaper;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text('Force page colour', style: text.titleSmall),
        const SizedBox(height: 2),
        Text(
          'Opens every PDF and EPUB in this colour, even white-page PDFs.',
          style: text.bodySmall?.copyWith(color: Shelf.parchmentDim),
        ),
        const SizedBox(height: 10),
        SegmentedButton<ForcedPaper>(
          segments: [
            for (final f in ForcedPaper.values)
              ButtonSegment(
                value: f,
                label: Text(f.label),
                icon: f.paper == null
                    ? null
                    : Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: f.paper,
                          shape: BoxShape.circle,
                          border: Border.all(color: f.ink!, width: 2),
                        ),
                      ),
              ),
          ],
          selected: {_value},
          onSelectionChanged: (s) {
            setState(() => _value = s.first);
            widget.prefs.forcedPaper = s.first;
            widget.onChanged(s.first);
          },
        ),
      ],
    );
  }
}
