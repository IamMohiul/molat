import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A text field that offers every value typed before. A new value is simply typed;
/// it becomes a suggestion for the next book once saved.
class SuggestField extends StatefulWidget {
  const SuggestField({
    super.key,
    required this.label,
    required this.controller,
    required this.options,
    this.icon,
    this.hint,
  });

  final String label;
  final TextEditingController controller;
  final List<String> options;
  final IconData? icon;
  final String? hint;

  @override
  State<SuggestField> createState() => _SuggestFieldState();
}

class _SuggestFieldState extends State<SuggestField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Iterable<String> _matches(TextEditingValue v) {
    final q = v.text.trim().toLowerCase();
    if (q.isEmpty) return widget.options;
    final starts = widget.options.where((o) => o.toLowerCase().startsWith(q));
    final contains = widget.options.where((o) => !o.toLowerCase().startsWith(q) && o.toLowerCase().contains(q));
    final all = [...starts, ...contains];
    // An exact match needs no dropdown.
    if (all.length == 1 && all.first.toLowerCase() == q) return const [];
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final hasOptions = widget.options.isNotEmpty;
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsBuilder: _matches,
      fieldViewBuilder: (context, controller, focus, onSubmit) => TextField(
        controller: controller,
        focusNode: focus,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => onSubmit(),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint ?? (hasOptions ? 'Pick one or type a new one' : 'Type to add'),
          prefixIcon: widget.icon == null ? null : Icon(widget.icon, color: Shelf.parchmentDim),
          suffixIcon: hasOptions
              ? IconButton(
                  tooltip: 'Show all ${widget.label.toLowerCase()} options',
                  icon: const Icon(Icons.arrow_drop_down),
                  onPressed: () {
                    if (focus.hasFocus) {
                      // Re-run the options for the current text.
                      final t = controller.text;
                      controller.value = TextEditingValue(text: '$t ');
                      controller.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
                    } else {
                      focus.requestFocus();
                    }
                  },
                )
              : null,
        ),
      ),
      optionsViewBuilder: (context, onSelected, options) {
        final list = options.toList();
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            color: Shelf.walnutRaised,
            elevation: 6,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240, maxWidth: 420),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 6),
                shrinkWrap: true,
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final highlighted = AutocompleteHighlightedOption.of(context) == i;
                  return InkWell(
                    onTap: () => onSelected(list[i]),
                    child: Container(
                      color: highlighted ? const Color(0x22C9A14A) : null,
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(list[i]),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
