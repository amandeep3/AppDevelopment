# Khel Toli

An offline party game app for one shared phone, with Indian word decks. No accounts, ads or internet needed. Built with Flutter for Android first, and kept iOS-compatible.

## Games
- **Odd One Out** (3-15 players): everyone gets the same word except one. Find the imposter.
- **Act It Out** (solo or 2-4 teams): act the word without speaking.
- **Forehead Guess**: hold the phone to your forehead and guess from the clues. Tilt down for correct, up to pass.

## Run it
You need Flutter 3.50 or newer.

    flutter pub get
    flutter run

**On a desktop browser**, for testing only:

    flutter run -d web-server --web-port 8080

Open http://localhost:8080. Press F12, then Ctrl+Shift+M for a phone-sized view. Keep the same port, because saved players are stored per address. Tilt needs a real phone; use the on-screen buttons instead.

## Check it

    flutter analyze
    flutter test

## Build it

    flutter build apk --debug            # test copy for a phone
    flutter build appbundle --release    # for Google Play

Google Play needs the bundle signed with your own key. Create the key once, keep a backup outside this folder, and never commit it:

    keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

Then create `android/key.properties` (git ignores it), using forward slashes in the path:

    storeFile=C:/path/to/upload-keystore.jks
    storePassword=...
    keyAlias=upload
    keyPassword=...

Without that file, release builds use a debug key, which Google Play rejects.

## Add or change words
Decks are JSON files in `assets/decks/`. Each card has a `word` and a `similar` word, which Odd One Out uses. To add a deck, create the file and list its name in `lib/core/services/deck_repository.dart`. Then update the expected deck sizes in `test/core/decks_test.dart`.

## Where things are
- `lib/app/`: theme, routes, app name
- `lib/core/`: models, services and widgets shared by all games
- `lib/features/`: one folder per game, plus home and players
- `tool/make_icons.py`: redraws the app icon in every size (needs Python and Pillow)
- `store/`: artwork for the Google Play listing

Scope, rules and current status are in [CLAUDE.md](CLAUDE.md).

## Fonts

Shrikhand by Jonny Pinhorn and Mukta by Ek Type, both under the SIL Open Font License 1.1. The licences are in `assets/fonts/`.
