---
version: 1
slug: "lib-screens-shelf-screen-dart"
primary_target: "lib/screens/shelf_screen.dart"
related_targets: []
---

# Shelf (home) surface

Scope: the app's home screen, the shelf, plus the drawer, add-book sheet, book card and readers that hang off it. Mode: Operate.

Audience/job: a reader keeping Bengali and English PDF/EPUB books on an Android phone; find a book by its spine and be reading in two taps.

Constraints: every metadata field optional; values typed once become dropdown suggestions; shelf arrangement follows the grouping the reader picks; no cover grid by default (user's binding idea).

## Direction contract

THESIS: The library is a wall of cloth-bound books on walnut shelves; books are found by their spines, and the cover appears only when one is taken down. Refuses the category's cover-grid library.

OWN-WORLD: Dark walnut ground (#2a1d17) with shelf boards (#4a3326) and a lit lip; bookcloth spines in a fixed family (maroon #6e1f2a, bottle green #1f4a3a, navy #23335c, tobacco #5b3a1f, aubergine #3d2a4a, slate teal #24464f, oxblood #5a1a1a, ochre cloth #6b5520); gold foil #c9a14a for titles, spine bands, the selected state and the one primary action; parchment #efe6d4 for reading text on dark. Tiro Bangla for foil titles, Hind Siliguri for UI. Spine width follows page count (clamped), height varies per book, reading progress is foil filling the foot band.

STORY: The reader sees their books arranged the way they chose (writer, genre, publisher, language), taps a spine, sees the cover and details, taps Read; adds books once from the + button and fills only what they want.

FIRST VIEWPORT: Top app bar: menu, মলাট in foil serif, search. Grouping chips row (All, Writer, Genre, Publisher, Language). Then shelves: foil serif label + count, spines standing on a walnut board with a lip shadow, wrapping to further boards. Gold FAB bottom right. Empty library: one bare shelf with a foil-lettered invitation to add the first book.

FORM: Cloth-bound Library, IMPECCABLE'S PICK, rank 1 of the grounded list, chosen by the user over the roll. seed:353ce703435ee98a. Signature move: tapping a spine slides it up out of the row while a sheet with the cover and details rises.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
