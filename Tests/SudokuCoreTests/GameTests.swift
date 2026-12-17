import XCTest
@testable import SudokuCore

final class GameTests: XCTestCase {
    private let puzzle = Puzzle("53..7....6..195....98....6.8...6...34..8.3..17...2...6.6....28....419..5....8..79")!
    private func empty(_ game: Game) -> [Int] { (0..<81).filter { game.values[$0] == 0 } }

    func testPlacingErasingAndUndoing() {
        var game = Game(puzzle)
        let cell = 2, right = puzzle.solution[2]
        XCTAssertFalse(game.place(1, at: 0), "a clue cannot be changed")
        XCTAssertTrue(game.place(right, at: cell))
        XCTAssertEqual(game.values[cell], right)
        XCTAssertEqual(game.mistakes, 0)
        XCTAssertEqual(game.remaining(right), 9 - puzzle.givens.count { $0 == right } - 1)
        // The same digit again takes it out.
        XCTAssertTrue(game.place(right, at: cell))
        XCTAssertEqual(game.values[cell], 0)
        XCTAssertEqual(game.undo(), cell)
        XCTAssertEqual(game.values[cell], right)
        XCTAssertEqual(game.undo(), cell)
        XCTAssertEqual(game.values[cell], 0)
        XCTAssertFalse(game.canUndo)
        XCTAssertFalse(game.erase(cell), "nothing to erase")
    }

    func testAWrongDigitIsAMistakeAndClashes() {
        var game = Game(puzzle)
        // Row 1 already has a 5.
        game.place(5, at: 2)
        XCTAssertTrue(game.isWrong(2))
        XCTAssertTrue(game.clashes(2))
        XCTAssertTrue(game.clashes(0))
        XCTAssertEqual(game.mistakes, 1)
        XCTAssertEqual(game.nextHint(), .mistake(cell: 2))
        game.erase(2)
        XCTAssertFalse(game.clashes(0))
        XCTAssertEqual(game.mistakes, 1, "a mistake stays counted once it is corrected")
    }

    func testNotesAreTidiedByADigitAndComeBackOnUndo() {
        var game = Game(puzzle)
        let cell = 2, digit = puzzle.solution[2], peer = 3
        XCTAssertTrue(game.toggleNote(digit, at: peer))
        XCTAssertTrue(game.toggleNote(9, at: cell))
        XCTAssertFalse(game.toggleNote(1, at: 0), "no notes on a clue")
        game.place(digit, at: cell)
        XCTAssertFalse(game.hasNote(digit, at: peer))
        XCTAssertEqual(game.notes[cell], 0)
        game.undo()
        XCTAssertTrue(game.hasNote(digit, at: peer))
        XCTAssertTrue(game.hasNote(9, at: cell))
        // Rubbing a note out again.
        game.toggleNote(9, at: cell)
        XCTAssertFalse(game.hasNote(9, at: cell))
    }

    func testFillNotesNotesWhatFitsAndIsOneUndo() {
        var game = Game(puzzle)
        game.fillNotes()
        for cell in empty(game) {
            XCTAssertTrue(game.hasNote(puzzle.solution[cell], at: cell))
            for peer in Units.peers[cell] where game.values[peer] != 0 { XCTAssertFalse(game.hasNote(game.values[peer], at: cell)) }
        }
        game.undo()
        XCTAssertEqual(game.notes, Array(repeating: 0, count: 81))
    }

    /// Following the hints to the end solves the puzzle, and each one is a digit from the solution.
    func testHintsSolveThePuzzle() {
        for level in Level.allCases {
            var rng = SeededGenerator(seed: UInt64(level.rawValue) + 100)
            var game = Game(PuzzleMaker.make(level, using: &rng))
            var taken = 0
            while let hint = game.takeHint() {
                guard case .place(let cell, let digit, let technique, let house, _) = hint else { return XCTFail("no mistakes were made") }
                XCTAssertEqual(digit, game.puzzle.solution[cell])
                XCTAssertTrue(technique == .nakedSingle || technique == .hiddenSingle)
                XCTAssertEqual(house != nil, technique == .hiddenSingle)
                game.place(digit, at: cell)
                taken += 1
            }
            XCTAssertTrue(game.isSolved)
            XCTAssertEqual(game.hints, taken)
            XCTAssertEqual(game.mistakes, 0)
            XCTAssertNil(game.undo(), "a solved puzzle stays solved")
        }
    }

    /// A hint in a hard puzzle says which technique clears the way.
    func testAHintNamesTheTechniqueThatClearsTheWay() {
        var rng = SeededGenerator(seed: 104)
        var game = Game(PuzzleMaker.make(.hard, using: &rng))
        var hardest = Level.beginner
        while let hint = game.nextHint(), case .place(let cell, let digit, _, _, let after) = hint {
            if let after { hardest = max(hardest, after.level) }
            game.place(digit, at: cell)
        }
        XCTAssertEqual(hardest, .hard)
    }

    func testRestartKeepsTheCount() {
        var game = Game(puzzle)
        game.place(5, at: 2)
        game.toggleNote(1, at: 3)
        game.restart()
        XCTAssertEqual(game.values, puzzle.givens)
        XCTAssertEqual(game.notes, Array(repeating: 0, count: 81))
        XCTAssertEqual(game.mistakes, 1)
        XCTAssertFalse(game.canUndo)
    }

    func testAGameSurvivesBeingSaved() throws {
        var game = Game(puzzle)
        game.place(puzzle.solution[2], at: 2)
        game.toggleNote(4, at: 3)
        game.elapsed = 75
        let restored = try JSONDecoder().decode(Game.self, from: JSONEncoder().encode(game))
        XCTAssertEqual(restored, game)
        XCTAssertTrue(restored.canUndo)
    }
}
