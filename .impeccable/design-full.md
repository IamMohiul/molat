---
name: Molat
description: A personal library of PDF and EPUB books, standing as cloth-bound spines on walnut shelves.
colors:
  walnut: "#2A1D17"
  walnut-deep: "#1F1510"
  walnut-raised: "#35261E"
  board: "#4A3326"
  board-lip: "#6A4A36"
  foil: "#C9A14A"
  foil-bright: "#E2BE6A"
  foil-dim: "#8E7240"
  parchment: "#EFE6D4"
  parchment-dim: "#BFAE92"
  rule: "#5A4335"
  danger: "#E07A5F"
  cloth-maroon: "#6E1F2A"
  cloth-bottle-green: "#1F4A3A"
  cloth-navy: "#23335C"
  cloth-tobacco: "#5B3A1F"
  cloth-aubergine: "#3D2A4A"
  cloth-slate-teal: "#24464F"
  cloth-oxblood: "#5A1A1A"
  cloth-ochre: "#584518"
typography:
  display:
    fontFamily: "Tiro Bangla, serif"
    fontSize: "30px"
    fontWeight: 400
    lineHeight: 1.2
  headline:
    fontFamily: "Tiro Bangla, serif"
    fontSize: "24px"
    fontWeight: 400
    lineHeight: 1.2
  title:
    fontFamily: "Tiro Bangla, serif"
    fontSize: "20px"
    fontWeight: 400
    lineHeight: 1.2
  spine-title:
    fontFamily: "Tiro Bangla, serif"
    fontSize: "13px"
    fontWeight: 400
    lineHeight: 1.2
  reading:
    fontFamily: "Tiro Bangla, serif"
    fontSize: "19px"
    fontWeight: 400
    lineHeight: 1.75
  body:
    fontFamily: "Hind Siliguri, sans-serif"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.43
  body-large:
    fontFamily: "Hind Siliguri, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
  label:
    fontFamily: "Hind Siliguri, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.2
  label-small:
    fontFamily: "Hind Siliguri, sans-serif"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.33
rounded:
  spine: "3px"
  cover: "3px"
  progress: "2px"
  field: "10px"
  pill: "999px"
spacing:
  spine-gap: "4px"
  xs: "6px"
  sm: "10px"
  shelf-side: "14px"
  md: "16px"
  run-gap: "18px"
  sheet: "20px"
  shelf-top: "22px"
  lg: "24px"
components:
  spine:
    backgroundColor: "{colors.cloth-maroon}"
    textColor: "{colors.foil-bright}"
    typography: "{typography.spine-title}"
    rounded: "{rounded.spine}"
    width: "28px to 60px"
    height: "128px to 164px"
  shelf-board:
    backgroundColor: "{colors.board}"
    height: "16px"
  group-pill:
    backgroundColor: "transparent"
    textColor: "{colors.parchment-dim}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "0 16px"
    height: "48px"
  group-pill-selected:
    backgroundColor: "{colors.foil}"
    textColor: "{colors.walnut-deep}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    padding: "0 16px"
    height: "48px"
  button-primary:
    backgroundColor: "{colors.foil}"
    textColor: "{colors.walnut-deep}"
    typography: "{typography.label}"
    rounded: "{rounded.pill}"
    height: "52px"
  fab:
    backgroundColor: "{colors.foil}"
    textColor: "{colors.walnut-deep}"
  input-field:
    backgroundColor: "{colors.walnut-deep}"
    textColor: "{colors.parchment}"
    rounded: "{rounded.field}"
  app-bar:
    backgroundColor: "{colors.walnut-deep}"
    textColor: "{colors.foil}"
    typography: "{typography.headline}"
  book-sheet:
    backgroundColor: "{colors.walnut-raised}"
    textColor: "{colors.parchment}"
    padding: "0 20px 24px"
---

# Design System: Molat

## Overview

**Creative North Star: "The Cloth-bound Library"**

Molat is a wall of cloth-bound books standing on dark walnut shelves. Books are found by their spines; a cover appears only when a book is taken down. The whole interface is the inside of a lamp-lit study: a dark wood ground, bookcloth in deep muted colours, and gold foil reserved for what matters (titles, the chosen option, the one primary action). Light comes from the foil and the board lips, not from bright surfaces.

Density is that of a real shelf: spines stand shoulder to shoulder with a 4px gap and wrap onto further boards, so a large library reads as a wall rather than a list. Everything around the shelf (app bar, grouping row, drawer, sheets, forms) is a quieter walnut layer that never competes with the spines. Material 3 supplies the mechanics; the theme recolours every surface into the walnut family so no stock Material grey or purple survives.

The shelf-of-spines metaphor is binding product truth (PRODUCT.md, Brand Commitments): books are never shown as a cover grid by default.

**Key Characteristics:**
- Dark walnut ground with tonal walnut layers instead of flat greys.
- A fixed family of eight bookcloth colours; a book keeps its colour for life.
- Gold foil as the single accent: titles, selection, the primary action, reading progress.
- Spine geometry carries data: width follows page count, foot band fills with reading progress.
- Bengali-first type: Tiro Bangla for foil titles and reading, Hind Siliguri for interface text.

## Colors

A low-key, warm-dark palette: walnut wood, deep bookcloth, gold foil and parchment.

### Primary
- **Gold Foil** (foil): titles in the app bar, shelf labels, spine bands and the progress foot band, the selected grouping pill, the filled primary button and the FAB, focus rings on fields, the cursor. It is the only accent.
- **Bright Foil** (foil-bright): lettering stamped on cloth (spine titles, cloth-cover titles), where foil needs extra lift against a dark cloth.
- **Dim Foil** (foil-dim): muted foil for secondary foil details.

### Secondary
- **Bookcloth family** (cloth-maroon, cloth-bottle-green, cloth-navy, cloth-tobacco, cloth-aubergine, cloth-slate-teal, cloth-oxblood, cloth-ochre): spine and fallback-cover colour, assigned by the book's seed (`seed % 8`) so a book never changes colour. Each spine renders the cloth as a rounded-spine gradient (35% darker edge, 6% lighter highlight, the cloth, 40% darker edge, at stops 0 / .35 / .65 / 1).

### Neutral
- **Walnut** (walnut): scaffold and page ground.
- **Deep Walnut** (walnut-deep): app bar, grouping row, drawer, reader night background, input fill, and the ink colour on foil.
- **Raised Walnut** (walnut-raised): bottom sheets and suggestion popups.
- **Shelf Board** (board) with **Lit Lip** (board-lip): the shelf plank and its 3px lit front edge.
- **Parchment** (parchment): reading text and primary text on dark; also the snackbar ground.
- **Dim Parchment** (parchment-dim): secondary text, counts, field labels, unselected pill text.
- **Rule** (rule): outlines, dividers, unselected pill borders, empty progress track, drag handle.
- **Danger** (danger): destructive actions only (Remove).

### Named Rules
**The One Foil Rule.** Gold foil is the only accent. A screen has one filled-foil action (the FAB, or the sheet's Read button); everything else uses foil as lettering or a line, never as a second filled surface.

**The Cloth For Life Rule.** A book's cloth colour comes from its seed and never changes. Don't reassign cloth by genre, state, or position.

**The Stamped Contrast Rule.** Foil lettering on cloth must reach 4.5:1. All eight cloths clear it with bright foil (5.2 to 7.4). Ochre cloth was darkened from #6B5520 (4.0:1) to #584518 (5.2:1) to meet it; any new cloth must be checked against #E2BE6A before it joins the family.

## Typography

**Display Font:** Tiro Bangla (with serif)
**Body Font:** Hind Siliguri (with sans-serif)

**Character:** A bookish Bengali-and-Latin serif used as foil lettering, set against a clear Bengali-capable sans for the working interface. Both render Bengali script correctly, which every text surface requires.

### Hierarchy
- **Display** (Tiro Bangla 400, 30px, 1.2): the drawer masthead and the empty-shelf invitation.
- **Headline** (Tiro Bangla 400, 24px, 1.2): app bar title (মলাট) in foil.
- **Title** (Tiro Bangla 400, 18 to 22px, 1.2): shelf labels (20px), book sheet title (22px, parchment), drawer facet headings (19px), reader title (18px).
- **Spine title** (Tiro Bangla 400, 13 to 16px scaled at 46% of spine width, 1.2): rotated a quarter turn, bright foil, two lines when the spine is 40px or wider, one otherwise.
- **Reading** (Tiro Bangla 400, 19px default, user-adjustable, 1.75): EPUB body text.
- **Body** (Hind Siliguri 400, 14px; 16px for lead paragraphs): details, notes, list entries.
- **Label** (Hind Siliguri 600, 14px, 1.2 line height): grouping pills and buttons. **Label small** (Hind Siliguri 500, 12px) for counts and progress text.

### Named Rules
**The Foil Serif Rule.** Tiro Bangla is lettering: names of things (the app, shelves, books, facets). Interface text (buttons, labels, counts, form text) is always Hind Siliguri.

**The Tight Line Box Rule.** Hind Siliguri has a tall line box; pill and chip labels set an explicit line height (1.2 to 1.25) so labels sit centred.

## Layout

A single-column phone layout. The shelf screen stacks: app bar, a 60px grouping row (horizontal scroll, 12px side padding, 8px between pills), then shelves in a scrolling list with 110px bottom padding to clear the FAB.

Each shelf: 22px above, a label row (foil serif name plus a dim count, inset 16px left / 14px right), then runs of spines inside a 168px-tall band with 14px side padding. Spines align to the board (bottom) with a 4px gap; when a run is full, packing continues on a new board 18px below. Each run ends on a 16px shelf board.

Sheets and forms use 20px horizontal padding (book sheet) and 16px (forms); the drawer insets text 24px. Vertical rhythm steps through 4, 6, 10, 14, 18, 22, 24.

## Elevation & Depth

Depth is mostly tonal: walnut-deep, walnut, walnut-raised and board are stacked wood tones, and app bars sit at elevation 0 with no scroll tint. Shadows are physical, soft and dark, cast by objects on the shelf, never decorative.

### Shadow Vocabulary
- **Board cast** (`0 7px 10px #00000099`): under every shelf board, onto the wall below.
- **Taken-down spine** (`0 14px 18px #00000099`): only on the selected spine while it rises.
- **Cover** (`0 6px 14px #00000099`): book covers in the sheet.
- **Staged file** (`0 4px 8px #00000080`): the small cover preview on the add-book form.

### Named Rules
**The Cast Shadow Rule.** A shadow means a physical object casting onto the wall: a board, a lifted book, a cover. Cards, buttons and sheets get tonal layering, not shadow.

## Shapes

Books are nearly square-cornered: spines 3px at the head and 1px at the foot, covers 3px, progress bars 2px. Interface controls are softer: fields and suggestion popups 10px, grouping pills, chips and buttons stadium-shaped. Foil detail is drawn as hairlines: two 1.2px bands near the spine head (3px apart, 4px inset each side), a 1px-bordered 6px foot band, a 1px foil frame inset 7% on cloth covers.

## Components

### Spine (signature)
The book itself. Cloth gradient, two foil bands 9px from the head, the rotated foil title, a progress foot band 7px from the foot that fills with foil as the book is read.
- **Width:** 22 + pageCount × 0.08, clamped 28 to 60px; 32px when the page count is unknown.
- **Height:** 128 + (seed mod 5) × 9px (128 to 164px), so a shelf has a ragged top like a real one.
- **Selected:** slides up 32% of its height (360ms, easeOutCubic) and gains the taken-down shadow; the book sheet rises 140ms later.
- **Accessibility:** each spine is a Semantics button with label "title, writer" and a selected state.

**Touch-target exception (cited).** Spines are 28 to 60dp wide with a 4dp gap, so narrow spines fall below Android's 48dp touch-target floor. This is a deliberate exception, not an oversight: PRODUCT.md's Brand Commitments state "The shelf-of-spines metaphor is the user's own core idea and is binding", and the direction contract's OWN-WORLD fixes "Spine width follows page count (clamped)". Padding spines to 48dp would erase the page-count encoding and the shelf. Mitigations that must stay: 28dp minimum width, every spine at least 128dp tall, the Semantics label, and search plus drawer filters as alternative routes to every book. The exception covers spines only; every other control meets 48dp.

### Shelf Board
A 16px board-coloured plank with a 3px lit lip on top and the board cast below. Also stands alone under the empty-shelf invitation.

### Grouping Pills
- **Style:** stadium, 48px minimum height, 16px horizontal padding, label 600.
- **Unselected:** transparent with a rule border and dim-parchment text.
- **Selected:** filled foil, deep-walnut text.
- **Active filter chip:** an outlined input chip in foil (foil border, foil text, foil delete icon).

### Buttons
- **Primary:** filled foil with deep-walnut ink, stadium, 52px tall in the sheet (Read / Continue reading), 54px on the empty shelf.
- **Secondary:** outlined icon buttons at 52 × 52px (edit, remove); outlined text button for "Show all books".
- **Destructive:** text button in danger.
- **FAB:** foil with deep-walnut icon, bottom right, hidden while the library is empty.

### Inputs / Fields
- **Style:** filled deep walnut, 10px radius, rule outline, dim-parchment label.
- **Focus:** 1.5px foil outline, foil floating label, foil cursor, 40% foil selection.
- **Suggestions:** raised-walnut popup, 10px radius, highlighted row tinted foil at about 13%.

### Book Sheet
Raised-walnut modal sheet with a rule drag handle. Cover (124px wide, 1.45 ratio) beside the parchment title, foil writer, progress text and a 4px foil progress bar on a rule track; then label/value detail rows (96px label column) and the action row.

### Cloth Cover (fallback)
When the file has no cover: the book's cloth, a 1px foil frame inset 7%, the bright-foil title, a short foil rule and the writer.

### Navigation
App bar in deep walnut, foil serif title, parchment icons. The drawer (deep walnut) opens with the foil masthead, a book count, "All books", then expandable facet sections (Writers, Genres, Publishers, Languages) whose entries turn foil when active; "Add …" rows are foil.

### Snackbar
Floating, parchment ground with deep-walnut text; action in maroon cloth.

## Do's and Don'ts

### Do:
- **Do** show books as spines on shelf boards by default; reveal the cover only when a book is taken down.
- **Do** derive spine width from page count (28 to 60px) and keep the cloth colour fixed per book.
- **Do** keep foil as the single accent, with one filled-foil action per screen.
- **Do** use Tiro Bangla for names of things and Hind Siliguri for interface text, and test every text surface with Bengali.
- **Do** build depth from walnut tones; reserve shadows for boards, lifted books and covers.
- **Do** give every spine a Semantics label and keep 48dp targets on all controls other than spines.

### Don't:
- **Don't** show a cover grid as the default library view.
- **Don't** add a second accent colour or fill secondary controls with foil.
- **Don't** let stock Material greys, purples or elevation tints through; every surface comes from the walnut family.
- **Don't** put foil lettering on a cloth below 4.5:1; extend the cloth family only with colours that clear it.
