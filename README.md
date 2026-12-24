# Ledger

A personal, local-first, open-source inventory tracker. Same architecture
as [`Fork`](../Fork)/[`Spine`](../Spine)/[`Roam`](../Roam): a local SQLite
database on the phone is the real data, mirrored (lossily) into a Joplin
note (the existing "Inventory" list) via a small backend service
([`ledger-backend`](../../Web%20Dev/Ledger-backend), private repo).

## What it does

- One flat, alphabetical list of everything in the house, each item with a
  quantity and a `Room > Area > Container` breadcrumb
- **Synonym-aware search**: each query word is expanded through a local
  synonym dictionary (`lib/data/synonyms.dart`) before substring matching,
  so "flashlight" finds a "Torch" and "cord" finds every cable and charger.
  Multi-word queries narrow (AND)
- Tap an item to rename it, change its quantity, attach a photo (stored in
  Joplin) or delete it
- Long-press to multi-select, then move or delete in bulk
- Add item suggests existing rooms, then the areas in that room, then the
  containers in that area
- No local database: the Joplin note is the only source of truth, and every
  read and write goes straight to `ledger-backend`. Optional biometric lock

## Screenshots

Sample data, not a real inventory.

| Inventory | Search "flashlight" | Search "cord" |
|:-:|:-:|:-:|
| <img src="docs/screenshots/01-inventory.png" width="240"> | <img src="docs/screenshots/02-search-flashlight.png" width="240"> | <img src="docs/screenshots/03-search-cord.png" width="240"> |

| Edit item | Multi-select | Move items | Add item |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/04-edit-item.png" width="200"> | <img src="docs/screenshots/05-multi-select.png" width="200"> | <img src="docs/screenshots/06-move-items.png" width="200"> | <img src="docs/screenshots/07-add-item.png" width="200"> |

## Build

```bash
flutter run
# or
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Note: this repo's canonical copy lives on an NTFS `noexec` mount, which
breaks `flutter build`'s Gradle step. Build from a copy on a normal
filesystem (e.g. `~/Ledger`) instead - same workaround `Fork` uses.
