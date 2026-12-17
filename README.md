# Sudoku

A native iPhone and iPad sudoku: puzzles made on the spot at five levels, every one solvable without guessing, on a
board that works in portrait and landscape. Built the same way as its siblings, Backgammon and Cribbage.

No ads, no in-app purchases, no account, no tracking and no network access.
Swift and SwiftUI, no third-party code. MIT licensed.

## Features

- **A new puzzle every time.** Puzzles are made on the device when you ask for one, not drawn from a list.
- **Never a guess.** Every puzzle has exactly one solution, and a solver that only uses logic has reached it before
  you see it.
- **Five levels, graded by technique.** A puzzle is as hard as the hardest step it takes, not as empty as it looks.
  Beginner needs only singles; Easy adds locked candidates; Medium pairs, triples and quads; Hard X-wings,
  swordfish, XY-wings and colouring; Expert W-wings, unique rectangles, jellyfish and XY-chains.
- **Hints that teach.** A hint rings the next cell that can be worked out and says why, naming the technique when
  it takes more than a single. It never fills the cell in.
- **Notes**, pencilled in by hand or all at once, and tidied as digits go in.
- **Mistakes marked as you go**, or not at all if you would rather find your own.
- **Unlimited undo**, a clock, and statistics for each level: best and average times, and how cleanly you solve.
- **Four board themes**, synthesised sound, haptics, and a keyboard if you have one.
- **The puzzle is saved** after every digit and picked up again when the app reopens.
- **VoiceOver** reads every cell, its notes and how the puzzle is going.

## Build

Needs Xcode 16 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
App/generate.sh                 # writes App/Local.xcconfig (signing team, git-ignored) and the .xcodeproj
open App/Sudoku.xcodeproj       # choose a simulator or your iPhone and Run
swift test                      # solver, puzzle maker and game tests, on the Mac
xcodebuild -project App/Sudoku.xcodeproj -scheme Sudoku \
    -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test   # finishes a puzzle by touch in the simulator
```

Run `App/generate.sh` again after adding or removing source files. App Store builds: see [RELEASING.md](RELEASING.md).

## Languages

English, Canadian English, Spanish, French and Canadian French. All the text is in
`App/Sources/Localizable.xcstrings`, keyed by the English. To add a language, open that file in Xcode and add it
there; to preview one, launch with `-AppleLanguages "(fr)"`.

## Layout

| Path | Purpose |
| --- | --- |
| `Sources/SudokuCore/` | Platform-neutral core: the solver and its techniques, the puzzle maker, levels, and the game in play |
| `App/` | The iPhone and iPad app: `project.yml`, `Sources/` (game model, board views, screens), assets |
| `Tests/SudokuCoreTests/` | Unit tests (`swift test`) |
| `App/UITests/` | UI tests that finish a puzzle by touch, and open a first one |
| `Tools/MakeIcon` | Draws the app icon: `swift run MakeIcon App/Assets.xcassets/AppIcon.appiconset/AppIcon.png` |
| `Tools/screenshots.sh` | Takes screenshots of the prepared positions into `Marketing/` |
| `Tools/asc.py` | App Store Connect listing automation |
| `Marketing/` | Screenshots, listing text, review notes |
| `docs/` | GitHub Pages site (landing page and privacy policy) |

## How a puzzle is made

1. A whole grid is filled at random.
2. Clues are taken away one at a time, in random order. A clue stays out only if the puzzle still has one solution,
   the logical solver still finishes it, and it has not become harder than the level asked for.
3. Digging stops when the puzzle has reached the level and is down to that level's number of clues. Most grids
   cannot be dug to the hardest levels at all, so the maker starts again with a new grid until one can.

The logical solver tries its techniques easiest first and goes back to the top after every step, so the hardest
technique it used is the hardest one the puzzle needs. That is the puzzle's level. A puzzle that needs only singles
is a Beginner's while it keeps 38 clues, and Easy below that. Making one takes a few hundredths of a second.

The same solver gives the hints, working from what is on the board at that moment.

## Launch arguments

For screenshots and testing:

- `-demo start`, `midgame`, `notes`, `almost` or `solved` opens the same prepared puzzle at five moments. The clock
  stands still unless `-demoFrozen NO` is given.
- `-demoSelect 30` chooses a cell (numbered from 0, row by row), `-demoNotes YES` turns notes on and
  `-demoHint YES` asks for a hint.
- `-demoHelp YES` opens How to Play, at `-demoHelpScroll 0.3` of the way down; `-demoSheet stats` or `settings`
  opens another page.
- `-demoLandscape YES` turns the screen sideways.
- `-demoFrame 669x951` draws the app in a box of that size, and `-demoFold across` or `-demoFold down` pretends to
  be a folding iPhone held half open.
- Any setting can be given the same way, for example `-theme midnight -level 4 -markMistakes NO`.

## Licence

MIT. See [LICENSE](LICENSE).
