# Releasing Sudoku

App Store name "Plain Sudoku", bundle ID `com.patlaplante.Sudoku`. Personal settings (`TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`) come from
`~/.config/mac-app-kit/defaults.env` or `./.release.env` (git-ignored). The API key is read from
`~/.appstoreconnect/private_keys/AuthKey_<id>.p8`.

## One-time setup

1. App Store Connect → Apps → + → New App: platform iOS, bundle ID `com.patlaplante.Sudoku`, name "Plain Sudoku".
   The App Store Connect API cannot create the app record.
2. App Privacy → Get Started → "Data Not Collected" → **Publish**. This has no public API either.

The app is not sold in China mainland: with it on the list, App Store Connect refuses a new app until two more
compliance forms are answered. `Tools/asc.py price` leaves it out.

## Each release

```sh
# bump MARKETING_VERSION and CURRENT_PROJECT_VERSION in App/project.yml, then:
Tools/release.sh              # archive, export and upload the build to App Store Connect
Tools/asc.py all              # listing text (Marketing/listing.json), screenshots, price, review contact, build
Tools/asc.py submit           # send it to App Review
```

`Tools/release.sh --no-upload` stops after exporting `build/Sudoku.ipa`.

## Screenshots

```sh
Tools/screenshots.sh          # builds for the simulator and writes Marketing/screenshot-*.png
```

It launches the prepared positions (`-demo midgame` and so on) on an iPhone Pro Max simulator, which gives the
6.9-inch size App Store Connect asks for. `Tools/screenshots.sh --duo` does the same on the outside of a folded
iPhone Duo, writing `Marketing/duo-*.png`, and `Tools/screenshots.sh --ipad` on a 13-inch iPad, writing
`Marketing/ipad-*.png`; upload them with `Tools/asc.py screenshots --duo` and `--ipad`.

## Folding iPhone

A script cannot open a simulator's hinge. To see the inner screen's layouts, draw the app in a box of its size on any
simulator, with a pretend crease for the half-open ones:

```sh
xcrun simctl launch booted com.patlaplante.Sudoku -demo midgame -demoFrame 669x951                    # open, upright
xcrun simctl launch booted com.patlaplante.Sudoku -demo midgame -demoFrame 951x669                    # open, sideways
xcrun simctl launch booted com.patlaplante.Sudoku -demo midgame -demoFrame 669x951 -demoFold across   # half open
xcrun simctl launch booted com.patlaplante.Sudoku -demo midgame -demoFrame 951x669 -demoFold down
```

## Icon

```sh
swift run MakeIcon App/Assets.xcassets/AppIcon.appiconset/AppIcon.png
```
