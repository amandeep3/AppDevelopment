# CLAUDE.md: Khel Toli, party game app, v0.1

## Goal
Build an offline, pass-one-phone party game app with Indian content. One Flutter codebase, Android first, iOS-compatible.

Working title: **Khel Toli** (no clash found on Google Play or the web, Dec 2026; trademark not checked). Keep the title in one constant.

## Status (25 Dec 2026)
| Milestone | State |
|---|---|
| 1. Setup, theme, home, roster | Done |
| 2. Decks, card picker, timer, scoreboard | Done |
| 3. Odd One Out, both modes | Done |
| 4. Act It Out | Done, waiting for review |
| 5. Forehead Guess with tilt | Built, tilt not yet tried on a real phone |
| 6. Polish, icon, README, debug APK | Done, waiting for review |
| 7. Bug fixes and animation | Done, waiting for review |
| 8. New look: Truck art | Done, waiting for review |

**Checks at Milestone 8:** `flutter analyze` clean, 67 tests pass. All three games tried in Chrome. Nothing has been run on a real phone yet.

**Open questions**
- Replace the 18 real cricketers (9 cards) in the Cricket deck before release? Recommended, not decided.
- Other doubtful words still to review: IPL, World Cup, Darr, Raaz, Tumbbad, Talaash, Padmaavat, Meetha paan, Thandai, Kanyadaan, and 90s India brand and character names (Walkman, Bajaj Chetak, Maruti 800, Tazos, Shaktimaan).

**Before the Play Store**
- Trademark search for "Khel Toli".
- Play Console account, release signing key, privacy policy, store listing.
- Test on a real Android phone: saved players, screen staying on, background pause, landscape switch, and tilt direction (down must mark Correct).

**Decisions so far**
- Look: Truck art, chosen over Matchbox and Kite day. Colours and lettering live in `lib/app/theme.dart`, painted decoration in `lib/core/widgets/truck_art.dart`. Shrikhand has one weight, so never bold it.
- Fonts (Shrikhand, Mukta) are bundled under the Open Font License. Keep their licence files in `assets/fonts/`.
- Pages are at most 600 wide, so tablets do not stretch them.
- Twist mode randomly swaps which word the majority gets, so `similar` words are not always the odd ones.
- Voting asks for confirmation before revealing the result.
- After a background pause, the timer waits for Resume. A dialog over the game also stops it, and it starts again when the dialog closes.
- Animations only bring things in, never fade screens out, so a double tap cannot skip a player. They are off when the phone asks for reduced motion.
- Vibration: Correct is one strong tap, Pass is two light ones, time up is three long ones. Sound would need a new package, not decided.
- Web is for desktop testing only: `flutter run -d web-server --web-port 8080`.

**Game rules chosen where the spec was silent**
- Act It Out: 1-5 rounds (default 3), equal turns per team, Correct +1, Skip 0. Players are optional.
- Forehead Guess: pick a player before each round, session scoreboard, Correct +1, Pass 0. Ignore tilts until the phone has been upright once.

**Repo**
- https://github.com/amandeep3/AppDevelopment (public), branch `main`. Commit author: SeeUlater.

**This PC**
- Flutter, JDK 17 and the Android SDK are in `E:\dev`.
- `sdkmanager` drops package names containing `;`. Use `android.exe sdk install <name>/<version>` from `cmdline-tools\latest\bin`.
- Keep `kotlin.incremental=false`: the pub cache is on C: and the project is on E:.

## How to work
- Build one milestone at a time. After each, run `flutter analyze` and `flutter test`, commit, update the Status section, summarise, and **stop for my review**.
- Use the latest stable Flutter and packages. Check current docs before using a package API.
- Ask before adding a dependency not listed here.
- Keep functions and widgets small. Start each module with a short doc comment: what it owns and what it does not.

## Scope
**In:** three games, shared player roster, decks, timer, scoreboard, locked-deck UI.
**Out:** backend, accounts, ads, analytics, real payments, online multiplayer, adult content.

## Stack
- Flutter (Dart, null safety)
- `flutter_riverpod` for state
- `shared_preferences` for roster and settings
- `sensors_plus` for tilt
- `wakelock_plus` to keep the screen on

## Structure
```
lib/
  app/            # theme, routes, constants
  core/
    models/       # Player, Team, Deck, GameSettings
    services/     # DeckRepository, RosterStore, TiltDetector, Entitlements
    widgets/      # timer, scoreboard, buttons
  features/
    home/
    roster/
    forehead/
    charades/
    imposter/
assets/decks/     # JSON
test/
```
- Game rules live in plain Dart classes with no Flutter imports, so they are unit-testable.
- Settings are encapsulated in classes with private fields and getters/setters. Setters validate ranges.
- Inject randomness and time so tests are deterministic.

## Deck format
```json
{
  "id": "cricket",
  "title": "Cricket",
  "free": true,
  "cards": [{ "word": "Yorker", "similar": "Bouncer" }]
}
```
`similar` is used by the imposter twist mode.

Create 4 free decks (Bollywood movies, Cricket, Indian street food, Office life) with 50 cards each, plus 2 locked decks (Shaadi, 90s India) with 20 each. Family-friendly. No song lyrics or film dialogues. Flag any doubtful entry for my review.

## Games

### 1. Forehead Guess
- Landscape. 3-second countdown, then a 60s round (30/60/90 configurable).
- Tilt screen **down** = correct. Tilt **up** = pass.
- `TiltDetector`: use accelerometer z. Trigger when |z| > 7 m/s², re-arm only when |z| < 3, so one tilt counts once. Verify the sign on a real device.
- On-screen correct/pass buttons as a fallback.
- End screen: score and list of guessed and passed words.

### 2. Act It Out (charades)
- Solo or 2-4 teams. 60s turns, configurable.
- The actor sees the word and taps Correct or Skip.
- Turns rotate. Scoreboard after each turn.

### 3. Odd One Out (imposter)
- 3-15 players, one imposter.
- **Twist mode (default):** the imposter gets the `similar` word and is not told.
- **Classic mode:** the imposter is told they have no word.
- Reveal flow: "Pass to <name>", press and hold to see, release to hide. Never leave a word visible on screen.
- Discussion timer (default 3 min), then the group agrees on one player and taps their name. On a tie, they discuss and pick again.
- If the imposter is picked, they get one spoken guess at the majority word; the group taps Right or Wrong.
- Scoring: imposter caught and guesses wrong, every other player +1. Imposter escapes or guesses right, imposter +2.

## Shared behaviour
- Add, edit, remove and save players. Block empty or duplicate names.
- No repeated card until a deck is used up, then reshuffle.
- Pause the timer when the app goes to the background.
- Confirm before leaving a game in progress.
- `Entitlements` interface with a fake implementation: locked decks show a lock and a "Coming soon" sheet. No prices yet.
- Dark theme, large text, large tap targets. Original artwork and wording only.

## Milestones
1. Project setup, theme, home, roster with persistence.
2. Deck loading, card picker, timer, scoreboard.
3. Odd One Out, both modes.
4. Act It Out.
5. Forehead Guess with tilt.
6. Polish, placeholder icon, README, debug APK.

## Google Play
- Release target: Google Play, Games category, Android first. No Play Games Services.
- App ID `com.kheltoli.app`. It is permanent after the first upload.
- Target API 36 or higher. Ship a release `.aab`.
- Signing details go in `android/key.properties`. Never commit it or the keystore.
- The release build must not request the internet permission.

## Done when
- A group can play all three games offline on an Android phone.
- `flutter analyze` is clean.
- Unit tests cover card selection, scoring, imposter assignment, timer and tilt re-arm.
