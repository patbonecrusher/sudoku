import Foundation
import SudokuCore

// The puzzle engine speaks English only. These give its names in the language of the device.

extension Level {
    var localizedName: String {
        switch self {
        case .beginner: String(localized: "Beginner")
        case .easy: String(localized: "Easy")
        case .medium: String(localized: "Medium")
        case .hard: String(localized: "Hard")
        case .expert: String(localized: "Expert")
        }
    }

    var localizedBlurb: String {
        switch self {
        case .beginner: String(localized: "Plenty of clues. One digit at a time is all it takes.")
        case .easy: String(localized: "Fewer clues, and sometimes a digit pinned to one line of a box.")
        case .medium: String(localized: "Pairs and triples to find. Notes start to earn their keep.")
        case .hard: String(localized: "X-wings, swordfish, XY-wings and coloring.")
        case .expert: String(localized: "W-wings, unique rectangles, jellyfish and chains. Still never a guess.")
        }
    }
}

extension Technique {
    var localizedName: String {
        switch self {
        case .nakedSingle: String(localized: "Naked single")
        case .hiddenSingle: String(localized: "Hidden single")
        case .pointingCandidates: String(localized: "Pointing candidates")
        case .boxLineReduction: String(localized: "Box-line reduction")
        case .nakedPair: String(localized: "Naked pair")
        case .hiddenPair: String(localized: "Hidden pair")
        case .nakedTriple: String(localized: "Naked triple")
        case .hiddenTriple: String(localized: "Hidden triple")
        case .nakedQuad: String(localized: "Naked quad")
        case .hiddenQuad: String(localized: "Hidden quad")
        case .xWing: String(localized: "X-wing")
        case .simpleColoring: String(localized: "Simple coloring")
        case .swordfish: String(localized: "Swordfish")
        case .xyWing: String(localized: "XY-wing")
        case .wWing: String(localized: "W-wing")
        case .uniqueRectangle: String(localized: "Unique rectangle")
        case .jellyfish: String(localized: "Jellyfish")
        case .xyChain: String(localized: "XY-chain")
        }
    }
}

extension Hint {
    /// The hint in words.
    var localizedText: String {
        switch self {
        case .mistake:
            return String(localized: "This digit is wrong. Nothing else works out until it is put right.")
        case .place(let cell, let digit, _, let house, let after):
            let row = cell / 9 + 1, column = cell % 9 + 1
            var text = switch house {
            case .row: String(localized: "\(digit) has only one place left in row \(row).")
            case .column: String(localized: "\(digit) has only one place left in column \(column).")
            case .box: String(localized: "\(digit) has only one place left in this box.")
            case nil: String(localized: "Row \(row), column \(column) can only be \(digit).")
            }
            if let after { text += " " + String(localized: "Technique: \(after.localizedName).") }
            return text
        }
    }
}

extension BoardTheme {
    var localizedName: String {
        switch id {
        case "classic": String(localized: "Classic")
        case "midnight": String(localized: "Midnight")
        case "burgundy": String(localized: "Burgundy")
        case "slate": String(localized: "Slate")
        default: name
        }
    }
}

extension TimeInterval {
    /// 5:07, or 1:02:09 past the hour.
    var clock: String {
        let seconds = Int(self)
        return seconds >= 3600 ? String(format: "%d:%02d:%02d", seconds / 3600, seconds / 60 % 60, seconds % 60) : String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    /// The same for VoiceOver: "5 minutes, 7 seconds".
    var spokenClock: String {
        Duration.seconds(Int(self)).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }
}
