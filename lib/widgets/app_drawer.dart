import 'package:material_ui/material_ui.dart';

import '../data/library.dart';
import '../data/scope.dart';
import '../models/book.dart';
import '../theme.dart';

/// Writers, genres, publishers and the rest. Tapping an entry shows its shelf;
/// a long press renames or removes it.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final library = LibraryScope.of(context);
    final text = Theme.of(context).textTheme;
    final count = library.books.length;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
              child: Text('মলাট', style: foilSerif(size: 30)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
              child: Text(
                count == 1 ? '1 book on the shelves' : '$count books on the shelves',
                style: text.bodySmall?.copyWith(color: Shelf.parchmentDim),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.shelves),
              title: const Text('All books'),
              selected: library.filter == null,
              selectedColor: Shelf.foil,
              onTap: () {
                library.clearFilter();
                Navigator.pop(context);
              },
            ),
            const Divider(indent: 16, endIndent: 16),
            for (final f in Facet.values) _FacetSection(facet: f, library: library),
          ],
        ),
      ),
    );
  }
}

class _FacetSection extends StatelessWidget {
  const _FacetSection({required this.facet, required this.library});
  final Facet facet;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final values = library.values(facet);
    final text = Theme.of(context).textTheme;
    final active = library.filter?.facet == facet;
    return ExpansionTile(
      initiallyExpanded: active,
      shape: const Border(),
      collapsedShape: const Border(),
      iconColor: Shelf.foil,
      textColor: Shelf.foil,
      title: Text(facet.plural, style: foilSerif(size: 19, color: active ? Shelf.foil : Shelf.parchment)),
      subtitle: Text(
        values.isEmpty
            ? 'None yet'
            : '${values.length} ${(values.length == 1 ? facet.label : facet.plural).toLowerCase()}',
        style: text.bodySmall?.copyWith(color: Shelf.parchmentDim),
      ),
      children: [
        for (final v in values)
          ListTile(
            contentPadding: const EdgeInsets.only(left: 32, right: 20),
            title: Text(v, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Text('${library.countFor(facet, v)}', style: text.labelMedium?.copyWith(color: Shelf.parchmentDim)),
            selected: active && library.filter?.value == v,
            selectedColor: Shelf.foil,
            onTap: () {
              library.setFilter(facet, v);
              Navigator.pop(context);
            },
            onLongPress: () => _manage(context, v),
          ),
        ListTile(
          contentPadding: const EdgeInsets.only(left: 32, right: 20),
          leading: const Icon(Icons.add, color: Shelf.foil),
          title: Text('Add ${facet.label.toLowerCase()}', style: const TextStyle(color: Shelf.foil)),
          onTap: () async {
            final name = await _askName(context, 'New ${facet.label.toLowerCase()}');
            if (name != null) await library.addValue(facet, name);
          },
        ),
      ],
    );
  }

  Future<void> _manage(BuildContext context, String value) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(value, style: foilSerif(size: 20)),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Rename'),
              subtitle: const Text('Every book with this name is updated'),
              onTap: () => Navigator.pop(ctx, 'rename'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Shelf.danger),
              title: const Text('Remove from list'),
              subtitle: const Text('Books keep their place; this field is cleared on them'),
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'rename') {
      final name = await _askName(context, 'Rename ${facet.label.toLowerCase()}', initial: value);
      if (name != null) await library.renameValue(facet, value, name);
    } else if (action == 'remove') {
      await library.removeValue(facet, value);
    }
  }
}

Future<String?> _askName(BuildContext context, String title, {String initial = ''}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Name'),
        onSubmitted: (v) => Navigator.pop(ctx, v.trim().isEmpty ? null : v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            final v = controller.text.trim();
            Navigator.pop(ctx, v.isEmpty ? null : v);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
