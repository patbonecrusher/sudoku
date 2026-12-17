import Observation
import SudokuCore
import SwiftUI

/// A puzzle as the screen shows it: the game itself plus the chosen cell, the clock, hints and messages.
@MainActor @Observable
final class GameModel {
    private(set) var game: Game
    /// The cell the next digit goes in.
    private(set) var selection: Int?
    /// When on, digits are pencilled in as notes.
    var notesMode = false
    /// The hint on screen, until the player does something about it.
    private(set) var hint: Hint?
    private(set) var message: String?
    /// True once the result of a solved puzzle should be on screen.
    private(set) var showingResult = false
    /// Whether the puzzle just solved was the fastest yet at its level.
    private(set) var wasBest = false
    /// Seconds on the clock. Kept apart from `game` so that a tick redraws the clock and nothing else.
    private(set) var elapsed: TimeInterval
    /// Counters that tick when a digit goes in, a note is made or a mistake is marked. The screen plays a haptic for each.
    private(set) var placeCount = 0
    private(set) var noteCount = 0
    private(set) var wrongCount = 0

    private var clock: Task<Void, Never>?
    private var messageTask: Task<Void, Never>?
    private let settings: AppSettings
    private let stats: StatsStore
    private let sounds: SoundPlayer
    /// Multiplies every pause. Zero in UI tests and screenshots, where the clock stands still too.
    var pace = 1.0

    init(game: Game, settings: AppSettings, stats: StatsStore, sounds: SoundPlayer) {
        self.game = game
        elapsed = game.elapsed
        self.settings = settings; self.stats = stats; self.sounds = sounds
        showingResult = game.isSolved
    }

    // MARK: What the screen asks

    var level: Level { game.puzzle.level }
    var canHint: Bool { !game.isSolved && hint == nil }
    var canErase: Bool { selection.map { !game.isGiven($0) && (game.values[$0] != 0 || game.notes[$0] != 0) } ?? false }
    var canUndo: Bool { game.canUndo && !game.isSolved }
    /// The digit in the chosen cell, or 0.
    var chosenDigit: Int { selection.map { game.values[$0] } ?? 0 }

    // MARK: What the player does

    /// Starts the clock, or starts it again after the app has been away.
    func resume() {
        clock?.cancel()
        guard !game.isSolved, pace > 0 else { return }
        let base = elapsed, started = Date.now
        clock = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(0.5))
                guard !Task.isCancelled, let self else { return }
                let now = (base + Date.now.timeIntervalSince(started)).rounded(.down)
                if now != self.elapsed { self.elapsed = now }
            }
        }
    }

    func stop() {
        clock?.cancel()
        save()
    }

    func select(_ cell: Int) {
        guard !game.isSolved else { return }
        selection = cell
    }

    /// Moves the chosen cell with the arrow keys.
    func move(dx: Int, dy: Int) {
        guard !game.isSolved else { return }
        let cell = selection ?? 40
        selection = (cell / 9 + dy + 9) % 9 * 9 + (cell % 9 + dx + 9) % 9
    }

    /// A digit from the pad: entered in the chosen cell, or noted there.
    func enter(_ digit: Int) {
        guard let cell = selection, !game.isSolved else { return }
        if notesMode && game.values[cell] == 0 {
            guard game.toggleNote(digit, at: cell) else { return }
            sounds.play(.note)
            noteCount += 1
        } else {
            guard game.place(digit, at: cell, tidyNotes: settings.tidyNotes) else { return }
            if game.values[cell] == 0 {
                sounds.play(.erase)
                noteCount += 1
            } else if game.isWrong(cell) && settings.markMistakes {
                sounds.play(.wrong)
                wrongCount += 1
            } else {
                sounds.play(.place)
                placeCount += 1
            }
        }
        changed()
    }

    func erase() {
        guard let cell = selection, game.erase(cell) else { return }
        sounds.play(.erase)
        noteCount += 1
        changed()
    }

    func undo() {
        guard let cell = game.undo() else { return }
        selection = cell
        sounds.play(.erase)
        noteCount += 1
        changed()
    }

    func fillNotes() {
        game.fillNotes()
        sounds.play(.note)
        changed()
    }

    func restart() {
        game.restart()
        selection = nil
        changed()
    }

    /// Rings the next cell that can be worked out and says why.
    func showHint() {
        guard canHint, let next = game.takeHint() else { return }
        say(nil)
        hint = next
        selection = next.cell
        save()
    }

    /// `-demoSelect 40` chooses a cell and `-demoNotes YES` turns notes on, for screenshots.
    func prepareForDemo(selection: Int?, notes: Bool) {
        self.selection = selection
        notesMode = notes
    }

    // MARK: Running the game

    private func changed() {
        hint = nil
        if game.isSolved {
            finish()
        } else {
            // With mistakes marked the wrong digits are already red; either way, say why nothing has happened.
            say(game.isFull ? String(localized: "Not quite: something is in the wrong place.") : nil)
            save()
        }
    }

    private func finish() {
        clock?.cancel()
        say(nil)
        game.elapsed = elapsed
        wasBest = stats.addSolved(game)
        selection = nil
        Self.discardSavedGame()
        Task {
            try? await Task.sleep(for: .seconds(0.5 * pace))
            sounds.play(.win)
            withAnimation(.smooth(duration: 0.3)) { showingResult = true }
        }
    }

    private func say(_ text: String?) {
        messageTask?.cancel()
        guard message != text else { return }
        withAnimation(.smooth(duration: 0.2)) { message = text }
    }

    // MARK: Saving

    private struct Saved: Codable {
        var game: Game
    }

    private static var saveURL: URL { URL.applicationSupportDirectory.appending(path: "game.json") }

    static var hasSavedGame: Bool { FileManager.default.fileExists(atPath: saveURL.path) }

    private func save() {
        guard !game.isSolved else { return }
        game.elapsed = elapsed
        guard let data = try? JSONEncoder().encode(Saved(game: game)) else { return }
        try? FileManager.default.createDirectory(at: URL.applicationSupportDirectory, withIntermediateDirectories: true)
        try? data.write(to: Self.saveURL, options: .atomic)
    }

    /// The puzzle that was being solved when the app last closed, if any.
    static func restore(settings: AppSettings, stats: StatsStore, sounds: SoundPlayer) -> GameModel? {
        guard let data = try? Data(contentsOf: saveURL), let saved = try? JSONDecoder().decode(Saved.self, from: data) else { return nil }
        return GameModel(game: saved.game, settings: settings, stats: stats, sounds: sounds)
    }

    static func discardSavedGame() {
        try? FileManager.default.removeItem(at: saveURL)
    }
}
