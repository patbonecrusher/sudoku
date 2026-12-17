import SudokuCore
import SwiftUI

/// How to play, for someone who never has: the one rule, the two ways to find a digit, and what notes are for, each
/// shown on a board.
struct RulesScreen: View {
    /// Shown unasked before a first puzzle, rather than opened from a menu.
    var firstTime = false

    @Environment(\.dismiss) private var dismiss
    @Environment(AppSettings.self) private var settings

    /// The demo puzzle at the first moment a solver would use the technique, and the hint it would give there.
    private static func example(_ wanted: Technique) -> (game: Game, hint: Hint)? {
        var game = Game(Demo.puzzle)
        while let hint = game.nextHint(), case .place(let cell, let digit, let technique, _, let after) = hint {
            if technique == wanted && after == nil { return (game, hint) }
            game.place(digit, at: cell)
        }
        return nil
    }

    private static let onlyDigit = example(.nakedSingle)
    private static let onlyPlace = example(.hiddenSingle)
    private static let noted: Game = {
        var game = Demo.game(named: "midgame")!
        game.fillNotes()
        return game
    }()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    if firstTime {
                        Text("New to sudoku? Here is the whole game in a couple of minutes. You can find this page again in the menu.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    aim
                    onlyDigit
                    onlyPlace
                    notes
                    levels
                    app
                    if firstTime {
                        Button("Start Playing", systemImage: "play.fill") { dismiss() }
                            .buttonStyle(ControlButtonStyle(accent: settings.theme.accent, wide: true))
                            .environment(\.isProminent, true)
                            .frame(maxWidth: 340)
                            .padding(.top, 6)
                    }
                }
                .frame(maxWidth: 560)
                .padding(16)
                .frame(maxWidth: .infinity)
            }
            // `-demoHelpScroll 0.5` opens the page halfway down, for screenshots.
            .defaultScrollAnchor(UnitPoint(x: 0.5, y: UserDefaults.standard.double(forKey: "demoHelpScroll")))
            .background(LinearGradient(colors: settings.theme.backdrop, startPoint: .top, endPoint: .bottom).ignoresSafeArea())
            .navigationTitle("How to Play")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(firstTime ? String(localized: "Skip") : String(localized: "Done")) { dismiss() }.accessibilityIdentifier("help-done")
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(settings.theme.accent)
    }

    // MARK: Sections

    private var aim: some View {
        Panel("The aim") {
            Prose("Fill every empty cell with a digit from 1 to 9, so that each row, each column and each of the nine heavy-lined boxes holds every digit exactly once.")
            Figure(game: Game(Demo.puzzle), selection: 40)
            Prose("The shaded cells are one row, one column and one box. No digit may appear twice in any of them. That is the only rule, and there is no arithmetic: the digits could as well be nine colors.")
            Prose("The digits printed in black are the clues. They cannot be changed, and they leave only one way to finish.")
        }
    }

    @ViewBuilder
    private var onlyDigit: some View {
        if let example = Self.onlyDigit {
            Panel("The only digit that fits") {
                Prose("Pick an empty cell and look along its row, down its column and around its box. Every digit you see there is ruled out. When eight are ruled out, the cell must be the ninth.")
                Figure(game: example.game, selection: example.hint.cell, hinted: example.hint.cell)
                Caption(example.hint.localizedText)
            }
        }
    }

    @ViewBuilder
    private var onlyPlace: some View {
        if let example = Self.onlyPlace {
            Panel("The only place for a digit") {
                Prose("Turn the question round. Pick a digit and a row, a column or a box, and ask where in it that digit can still go. When only one cell is left, it goes there, however many other digits that cell could have held.")
                Figure(game: example.game, selection: example.hint.cell, hinted: example.hint.cell)
                Caption(example.hint.localizedText)
                Prose("Those two questions solve every Beginner puzzle, and most of the others.")
            }
        }
    }

    private var notes: some View {
        Panel("Notes") {
            Prose("When a cell could still be two or three digits, pencil them in small. Notes show where two cells in a row must share the same two digits, or where a digit is pinned to one line of a box, and that rules it out elsewhere.")
            Figure(game: Self.noted)
            Prose("Harder puzzles are solved by rubbing notes out until a cell has only one left.")
        }
    }

    private var levels: some View {
        Panel("The levels") {
            Prose("A puzzle is as hard as the hardest step it takes, not as empty as it looks. None of them ever needs a guess.")
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Level.allCases) { level in
                    VStack(alignment: .leading, spacing: 1) {
                        Text(level.localizedName).font(.subheadline.weight(.semibold))
                        Text(level.localizedBlurb).font(.footnote).foregroundStyle(.white.opacity(0.7)).fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var app: some View {
        Panel("In this app") {
            Tip("hand.tap", "Tap a cell, then a digit. Tap the same digit again to take it out.")
            Tip("pencil", "Turn Notes on to pencil digits in. Fill In Notes, in the menu, pencils in everything that is not already ruled out.")
            Tip("lightbulb", "A hint rings the next cell that can be worked out and says why. It never fills it in for you.")
            Tip("arrow.uturn.backward", "Undo takes back as many steps as you like.")
            Tip("number", "The small number under each key is how many of that digit are still to be placed.")
            Tip("keyboard", "With a keyboard: arrows and digits, delete to erase, N for notes, U to undo and H for a hint.")
        }
    }
}

/// A titled block of the page.
private struct Panel<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.system(.title3, design: .serif, weight: .bold)).accessibilityAddTraits(.isHeader)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.07), in: .rect(cornerRadius: 18))
    }
}

/// A paragraph.
private struct Prose: View {
    let text: LocalizedStringKey

    init(_ text: LocalizedStringKey) { self.text = text }

    var body: some View {
        Text(text).font(.subheadline).foregroundStyle(.white.opacity(0.85)).fixedSize(horizontal: false, vertical: true)
    }
}

/// What a figure shows, in the words the hint button would use.
private struct Caption: View {
    let text: String
    @Environment(AppSettings.self) private var settings

    init(_ text: String) { self.text = text }

    var body: some View {
        Label(text, systemImage: "lightbulb.fill")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(settings.theme.accent)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// A board as an illustration.
private struct Figure: View {
    let game: Game
    var selection: Int?
    var hinted: Int?

    var body: some View {
        BoardView(game: game, selection: selection, hinted: hinted, highlightSame: false)
            .frame(maxWidth: 300)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .accessibilityHidden(true)
    }
}

/// One thing to know about the controls.
private struct Tip: View {
    let symbol: String, text: LocalizedStringKey
    @Environment(AppSettings.self) private var settings

    init(_ symbol: String, _ text: LocalizedStringKey) {
        self.symbol = symbol; self.text = text
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol).foregroundStyle(settings.theme.accent).frame(width: 24)
            Prose(text)
        }
        .accessibilityElement(children: .combine)
    }
}
