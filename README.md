<p align="center">
  <img src="docs/icon.png" width="96" alt="মলাট app icon: a gold-foil ম in a foil frame on maroon bookcloth">
</p>

<h1 align="center">মলাট · Molat</h1>

<p align="center">
  A personal bookshelf for PDF and EPUB books on Android.<br>
  Books stand on the shelf by their spines; take one down to see its cover and read.
</p>

<p align="center">
  <a href="https://github.com/IamMohiul/molat/releases/latest"><b>⬇ Download the latest release</b></a>
</p>

> **বাংলায়:** মলাট একটা বইয়ের তাক। PDF বা EPUB একবার যোগ করলে সেটা তাকে থেকে যায়, বারবার ফাইল ম্যানেজার ঘাঁটতে হয় না। লেখক, জনরা, প্রকাশনী, ভাষা যা দেবেন সেই অনুযায়ী তাক সাজানো যায়। বই প্রথমে পিঠ দেখিয়ে দাঁড়িয়ে থাকে; চাপলে মলাট দেখা যায়।

---

## Download

| Your phone | File |
|---|---|
| Almost every phone from the last ~7 years | [molat-arm64.apk](https://github.com/IamMohiul/molat/releases/latest/download/molat-arm64.apk) |
| Older 32-bit phones | [molat-armv7.apk](https://github.com/IamMohiul/molat/releases/latest/download/molat-armv7.apk) |
| Not sure? Works on every phone (bigger) | [molat-universal.apk](https://github.com/IamMohiul/molat/releases/latest/download/molat-universal.apk) |

**Install:** open the downloaded APK on your phone. Android will ask you to allow installs from your browser or file manager the first time.

> This is a pre-Play-Store build, signed with a development key. A later Play Store version will be signed with a different key, so moving to it will need an uninstall (and the books re-added).

## Screenshots

<p>
  <img src="docs/screenshots/shelf.jpg" width="200" alt="The shelf: cloth-bound spines on a walnut board, their widths following page count">
  <img src="docs/screenshots/book.jpg" width="200" alt="A book taken down: it lifts out of the row and its cover and details rise from below">
  <img src="docs/screenshots/reader.jpg" width="200" alt="Reading a Bengali EPUB in the night theme">
</p>
<p>
  <img src="docs/screenshots/add.jpg" width="200" alt="Adding a book: every field optional, values typed once are suggested again">
  <img src="docs/screenshots/menu.jpg" width="200" alt="The side menu: writers, genres, publishers, languages, translators, series">
  <img src="docs/screenshots/empty.jpg" width="200" alt="The empty shelf">
</p>

## What it does

**The shelf**
- Books stand by their spines, cloth-bound with gold-foil titles. A spine's thickness follows the book's page count, and a foil band at its foot fills as you read.
- Tap a spine: the book lifts out of the row and its cover and details rise from below. Two taps from shelf to reading.
- Arrange the shelves by **writer, genre, publisher, language, translator or series**, or show them all; sort by title, recently added or recently read. Search across titles and details.

**Adding books**
- Pick a PDF or EPUB once. Molat keeps its own copy, so the book stays on the shelf even if the original file moves or is deleted.
- **Add a whole folder:** choose a folder and every PDF and EPUB inside it (sub-folders included) comes in together. Review them first: edit any book's details, fill a writer, genre, publisher or language for all of them at once, leave some out, or put them all on the shelf now and edit later. Books already on the shelf are flagged.
- Every detail is optional. Anything you type once (a writer, a genre, a publisher…) is offered as a suggestion for the next book.
- EPUBs fill in their own title, writer, publisher and language. PDFs get their first page as a cover; EPUBs without a cover get a cloth cover with a foil title.

**The side menu**
- Lists every writer, genre, publisher, language, translator and series, with counts. Tap one to see only its books.
- Add entries directly, or long-press to rename (updates every book) or remove.

**Reading**
- PDF and EPUB, one page at a time, with a **page-curl animation**: the bottom-right corner lifts and follows your finger like a real page. Tap the right or left edge to turn.
- **Reading brightness**: an in-app brightness switch with a % slider, used only while a book is open.
- **Force page colour**: open every PDF and EPUB in **Dark** or **Vintage** paper, even white-page PDFs.
- EPUB: text size, Night / Paper / Day page colours, table of contents, chapter jumps.
- PDF: pinch to zoom, go to page.
- Your place in every book is remembered.

Everything works offline. No account, no tracking; books stay on your phone.

## Build it yourself

Requires [Flutter](https://flutter.dev) 3.50+ and the Android SDK.

```sh
flutter pub get
flutter build apk --release --split-per-abi
```

Release signing reads `android/key.properties` (see `android/key.properties.example`); without it the build is signed with the debug key.

On Windows, if the project and the pub cache are on different drives, `android/gradle.properties` already sets `kotlin.incremental=false` to avoid a Kotlin cache error.

## Project layout

```
lib/
  data/       library storage, EPUB parser, file import
  models/     book and metadata
  screens/    shelf, add/edit form, PDF and EPUB readers
  widgets/    spine, shelf board, book sheet, page curl, reader settings
assets/
  google_fonts/   Tiro Bangla and Hind Siliguri (bundled, SIL Open Font License)
  icon/           app icon source art
```

Design notes live in [DESIGN.md](DESIGN.md) and product notes in [PRODUCT.md](PRODUCT.md).

## Credits

- Fonts: [Tiro Bangla](https://fonts.google.com/specimen/Tiro+Bangla) by Tiro Typeworks and [Hind Siliguri](https://fonts.google.com/specimen/Hind+Siliguri) by the Indian Type Foundry, under the SIL Open Font License (licence texts in `assets/google_fonts/`).
- PDF rendering: [pdfrx](https://pub.dev/packages/pdfrx) (PDFium).
