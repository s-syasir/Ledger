# Ledger

A personal, local-first, open-source inventory tracker. Same architecture
as [`Fork`](../Fork)/[`Spine`](../Spine)/[`Roam`](../Roam): a local SQLite
database on the phone is the real data, mirrored (lossily) into a Joplin
note (the existing "Inventory" list) via a small backend service
([`ledger-backend`](../../Web%20Dev/Ledger-backend), private repo).

## Status

Scaffold only - `flutter create` skeleton, package id `com.yasir.ledger`.
Nothing built yet. Two things make this one different from Fork/Spine/Roam,
both flagged up front so they don't get lost:

1. **The underlying inventory data needs actual organizing first** - the
   existing "Inventory" note is a mess by the user's own admission. A
   straight port of disorganized data into a nicer app doesn't fix that;
   the note itself (categories, naming) needs cleanup as part of this,
   not after.
2. **Synonym-aware search is a real feature, not a nice-to-have.** Typing
   a word related to an item (not just its literal name) should surface
   it - e.g. searching "flashlight" should find something tagged/named
   "torch." This needs actual design thought (a local synonym dictionary?
   manually-tagged aliases per item? something else) before it's built -
   it's not solved by copying Fork's plain substring-match search.

Next steps, in order:

1. Go through the existing Inventory note and figure out what
   categories/structure it should actually have
2. Decide the synonym-matching approach
3. Design the local schema + Joplin note format
4. Build `ledger-backend`'s note parsing/sync, mirroring `Fork-backend`'s
   `placeNote.ts` pattern
5. Build the Flutter app's data layer + UI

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
