import Observation
import SudokuCore
import SwiftUI

/// The player's record at one level.
struct LevelRecord: Codable, Equatable {
    var started = 0, solved = 0
    /// Solved without a wrong digit or a hint.
    var flawless = 0
    var bestTime: Double?
    var totalTime = 0.0
    var mistakes = 0, hints = 0

    var averageTime: Double { solved == 0 ? 0 : totalTime / Double(solved) }
}

/// Lifetime statistics, kept in UserDefaults.
@MainActor @Observable
final class StatsStore {
    private struct Saved: Codable {
        var levels: [Int: LevelRecord] = [:]
    }

    private var saved = Saved() { didSet { if let data = try? JSONEncoder().encode(saved) { defaults.set(data, forKey: "stats") } } }
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: "stats"), let decoded = try? JSONDecoder().decode(Saved.self, from: data) { saved = decoded }
    }

    func record(for level: Level) -> LevelRecord { saved.levels[level.rawValue] ?? LevelRecord() }
    var isEmpty: Bool { saved.levels.isEmpty }

    func addStart(_ level: Level) {
        var record = record(for: level)
        record.started += 1
        saved.levels[level.rawValue] = record
    }

    /// A solved puzzle. Returns true if it was the fastest yet at its level.
    @discardableResult
    func addSolved(_ game: Game) -> Bool {
        var record = record(for: game.puzzle.level)
        let best = record.bestTime.map { game.elapsed < $0 } ?? true
        record.solved += 1
        // A puzzle opened from a prepared position was never counted as started.
        record.started = max(record.started, record.solved)
        if game.mistakes == 0 && game.hints == 0 { record.flawless += 1 }
        if best { record.bestTime = game.elapsed }
        record.totalTime += game.elapsed
        record.mistakes += game.mistakes
        record.hints += game.hints
        saved.levels[game.puzzle.level.rawValue] = record
        return best
    }

    func reset() { saved = Saved() }
}
