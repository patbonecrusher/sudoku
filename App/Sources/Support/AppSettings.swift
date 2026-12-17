import Observation
import SudokuCore
import SwiftUI

/// The player's preferences, kept in UserDefaults.
@MainActor @Observable
final class AppSettings {
    var themeID: String { didSet { defaults.set(themeID, forKey: "theme") } }
    var soundOn: Bool { didSet { defaults.set(soundOn, forKey: "sound") } }
    var hapticsOn: Bool { didSet { defaults.set(hapticsOn, forKey: "haptics") } }
    /// Show a wrong digit in red as soon as it is entered.
    var markMistakes: Bool { didSet { defaults.set(markMistakes, forKey: "markMistakes") } }
    /// Tint the row, column and box of the chosen cell.
    var highlightHouses: Bool { didSet { defaults.set(highlightHouses, forKey: "highlightHouses") } }
    /// Tint every cell that holds the same digit as the chosen one.
    var highlightSame: Bool { didSet { defaults.set(highlightSame, forKey: "highlightSame") } }
    /// Rub a digit out of the notes around it when it is entered.
    var tidyNotes: Bool { didSet { defaults.set(tidyNotes, forKey: "tidyNotes") } }
    var showClock: Bool { didSet { defaults.set(showClock, forKey: "showClock") } }
    /// Whether the how-to-play page has been offered before a first puzzle.
    var seenHowToPlay: Bool { didSet { defaults.set(seenHowToPlay, forKey: "seenHowToPlay") } }

    var level: Level { didSet { defaults.set(level.rawValue, forKey: "level") } }

    var theme: BoardTheme { BoardTheme.all.first { $0.id == themeID } ?? BoardTheme.all[0] }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: ["theme": BoardTheme.all[0].id, "sound": true, "haptics": true, "markMistakes": true, "highlightHouses": true,
                                     "highlightSame": true, "tidyNotes": true, "showClock": true, "level": Level.easy.rawValue])
        themeID = defaults.string(forKey: "theme") ?? BoardTheme.all[0].id
        soundOn = defaults.bool(forKey: "sound")
        hapticsOn = defaults.bool(forKey: "haptics")
        markMistakes = defaults.bool(forKey: "markMistakes")
        highlightHouses = defaults.bool(forKey: "highlightHouses")
        highlightSame = defaults.bool(forKey: "highlightSame")
        tidyNotes = defaults.bool(forKey: "tidyNotes")
        showClock = defaults.bool(forKey: "showClock")
        seenHowToPlay = defaults.bool(forKey: "seenHowToPlay")
        level = Level(rawValue: defaults.integer(forKey: "level")) ?? .easy
    }
}
