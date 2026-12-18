# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

Flutter (native Android). Chosen by the user over a PWA and React Native. Android Studio + Android SDK (platforms 35–37, build-tools 36) already on the dev machine; Flutter SDK installed at `D:\flutter`.

## Users

A reader who keeps a personal library of PDF and EPUB books on their Android phone, often Bengali books alongside English ones. Today those files are scattered in the file manager and have to be dug out every time they want to read.

## Product Purpose

Molat (মলাট) is a personal bookshelf that happens to read books. A file is imported once, copied into the app, and lives on the shelf from then on. Each book can carry optional metadata (writer, genre, publisher, language and more), and the shelf can be arranged by any of those. Success: the reader opens the app, sees their library standing on shelves arranged the way they chose, finds a book by its spine, and is reading in two taps.

## Positioning

A file library that behaves like a physical shelf: books show their spines until picked, and the reader's own metadata decides how the shelves are arranged.

## Operating Context

- Import: pick PDF/EPUB files from the system file picker, or a whole folder (sub-folders included) with a review step where details can be edited per book, shared across all, or skipped. The app keeps its own copy, so the original file can move or be deleted.
- Metadata form on import. Every field is optional. Values typed once (a writer, a genre, a publisher, a language) become suggestions in a dropdown for later books.
- Left navigation drawer lists Writers, Genres, Publishers, Languages. Entries can also be added (and managed) from there directly.
- Shelf arrangement: group/sort by writer, genre, publisher, language, or none.
- Shelf shows spines (title, writer) by default; tapping a spine reveals the cover and details, with a read action.
- Reading PDF and EPUB, with progress remembered per book.

## Capabilities and Constraints

- Interface language: English. Book metadata itself is often Bengali, so every text surface must render Bengali script correctly (spine text, lists, reader).
- App name: মলাট (Molat). Renamed from বাতিঘর (Baatighar) on 2026-12-18, because Baatighar is also the name of a well-known Bangladeshi bookstore chain. The Android package id stays com.baatighar.baatighar so installed copies keep their library.
- Offline only; no accounts, no cloud sync (not requested).
- Undecided: backup/export of the library, reading themes beyond the basics.

## Brand Commitments

- Name: মলাট / Molat ("book cover"): the shelf's signature moment is a spine giving way to its cover.
- The shelf-of-spines metaphor is the user's own core idea and is binding: books are not shown as a cover grid by default.

## Evidence on Hand

No real book files, covers, or logos are bundled. Demonstration covers/spines must be generated from the user's imported files; nothing about real publishers or titles is to be fabricated in shipped content.

## Product Principles

1. The shelf is the home: every book stays where the reader put it, never back in the file manager.
2. Metadata is a gift, not a chore: nothing is required, and anything typed once is offered again.
3. The reader's arrangement wins: shelves reflect the grouping they picked.
4. Two taps to reading: spine → book → open.
