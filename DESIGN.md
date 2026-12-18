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

<!-- impeccable:design-map -->
Name: Molat
Colors: primary: foil #C9A14A; secondary: cloth-maroon #6E1F2A; neutral: walnut #2A1D17; primary: foil-bright #E2BE6A; primary: foil-dim #8E7240; secondary: cloth-bottle-green #1F4A3A (+14 more in the sidecar)
Fonts: Tiro Bangla (display, headline, title, spine-title, reading); Hind Siliguri (body, body-large, label, label-small)
Type sizes: display 30px, headline 24px, title 20px, spine-title 13px, reading 19px, body 14px, body-large 16px, label 14px, label-small 12px
Spacing: spine-gap 4px, xs 6px, sm 10px, shelf-side 14px, md 16px, run-gap 18px, sheet 20px, shelf-top 22px, lg 24px
Radius: spine 3px, cover 3px, progress 2px, field 10px, pill 999px
North Star: "The Cloth-bound Library"
Rules:
- The One Foil Rule. Gold foil is the only accent.
- The Cloth For Life Rule. A book's cloth colour comes from its seed and never changes.
- The Stamped Contrast Rule. Foil lettering on cloth must reach 4.5:1.
- The Foil Serif Rule. Tiro Bangla is lettering: names of things (the app, shelves, books, facets).
- The Tight Line Box Rule. Hind Siliguri has a tall line box; pill and chip labels set an explicit line height (1.2 to 1.25) so labels sit centred.
- The Cast Shadow Rule. A shadow means a physical object casting onto the wall: a board, a lifted book, a cover.
Elevation:
- Board cast: 0 7px 10px #00000099
- Taken-down spine: 0 14px 18px #00000099
- Cover: 0 6px 14px #00000099
- Staged file: 0 4px 8px #00000080
Don't:
- Don't show a cover grid as the default library view.
- Don't add a second accent colour or fill secondary controls with foil.
- Don't let stock Material greys, purples or elevation tints through; every surface comes from the walnut family.
- Don't put foil lettering on a cloth below 4.5:1; extend the cloth family only with colours that clear it.
Do:
- Do show books as spines on shelf boards by default; reveal the cover only when a book is taken down.
- Do derive spine width from page count (28 to 60px) and keep the cloth colour fixed per book.
- Do keep foil as the single accent, with one filled-foil action per screen.
- Do use Tiro Bangla for names of things and Hind Siliguri for interface text, and test every text surface with Bengali.
- Do build depth from walnut tones; reserve shadows for boards, lifted books and covers.
- Do give every spine a Semantics label and keep 48dp targets on all controls other than spines.
Components (15): Spine (signature), Shelf Board, Grouping Pills, Buttons, Book Sheet, Cloth Cover (fallback), Navigation, Snackbar, Spine, Shelf Label, Primary Button, Outlined Icon Button, Text Field, App Bar, Cloth Cover
Full: .impeccable/design-full.md (read a section when you need its detail)
