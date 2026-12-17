import XCTest
@testable import SudokuCore

final class PuzzleTests: XCTestCase {
    func testAFilledGridHasEveryDigitInEveryHouse() {
        var rng = SeededGenerator(seed: 1)
        let solution = SolvedGridFiller.generate(using: &rng)
        for house in Units.all { XCTAssertEqual(Set(house.map { solution[$0] }), Set(1...9)) }
    }

    /// Every puzzle has one solution, logic alone reaches it, and it is the level that was asked for.
    func testPuzzlesAreUniqueSolvableAndGradedAsAsked() {
        for level in Level.allCases {
            for seed in 0..<4 {
                var rng = SeededGenerator(seed: UInt64(seed) &* 7919 &+ UInt64(level.rawValue))
                let puzzle = PuzzleMaker.make(level, using: &rng)
                XCTAssertEqual(puzzle.level, level)
                XCTAssertTrue(BruteForceSolver.hasUniqueSolution(puzzle.givens))
                let (board, trace) = LogicalSolver.solve(SolverBoard(givens: puzzle.givens))
                XCTAssertTrue(trace.solved)
                XCTAssertEqual(board.values, puzzle.solution)
                XCTAssertEqual(Level.grade(trace, clues: puzzle.clues), level)
                XCTAssertEqual(trace.techniques.map(\.level).max() ?? .beginner, level == .easy && trace.techniques.allSatisfy { $0.level == .beginner } ? .beginner : level)
                for cell in 0..<81 where puzzle.givens[cell] != 0 { XCTAssertEqual(puzzle.givens[cell], puzzle.solution[cell]) }
            }
        }
    }

    func testABeginnersPuzzleKeepsPlentyOfClues() {
        var rng = SeededGenerator(seed: 42)
        XCTAssertGreaterThanOrEqual(PuzzleMaker.make(.beginner, using: &rng).clues, Level.beginnerClues)
    }

    func testTheSameSeedMakesTheSamePuzzle() {
        var a = SeededGenerator(seed: 9), b = SeededGenerator(seed: 9)
        XCTAssertEqual(PuzzleMaker.make(.medium, using: &a), PuzzleMaker.make(.medium, using: &b))
    }

    func testAPuzzleFromText() {
        let puzzle = Puzzle("53..7....6..195....98....6.8...6...34..8.3..17...2...6.6....28....419..5....8..79")
        XCTAssertEqual(puzzle?.clues, 30)
        XCTAssertEqual(puzzle?.solution.prefix(9).map { $0 }, [5, 3, 4, 6, 7, 8, 9, 1, 2])
        // Two solutions, and too short.
        XCTAssertNil(Puzzle(String(repeating: ".", count: 81)))
        XCTAssertNil(Puzzle("123"))
    }
}
