/// A puzzle and its answer. Cells are numbered 0 to 80, row by row; 0 in `givens` is an empty cell.
public struct Puzzle: Codable, Equatable, Sendable {
    public let givens: [Int]
    public let solution: [Int]
    public let level: Level

    public init(givens: [Int], solution: [Int], level: Level) {
        precondition(givens.count == 81 && solution.count == 81)
        self.givens = givens
        self.solution = solution
        self.level = level
    }

    /// A puzzle from 81 characters, with `.` or `0` for an empty cell. Nil unless it has exactly one solution that
    /// logic alone reaches.
    public init?(_ text: String) {
        let givens = text.compactMap { $0 == "." ? 0 : $0.wholeNumberValue }
        guard givens.count == 81, BruteForceSolver.hasUniqueSolution(givens) else { return nil }
        let (board, trace) = LogicalSolver.solve(SolverBoard(givens: givens))
        guard let level = Level.grade(trace, clues: givens.count { $0 != 0 }) else { return nil }
        self.init(givens: givens, solution: board.values, level: level)
    }

    public var clues: Int { givens.count { $0 != 0 } }
}

/// Makes puzzles. Every one has a single solution that can be reached without guessing, and is graded by the hardest
/// technique that takes.
public enum PuzzleMaker {
    /// A new puzzle of the level asked for.
    ///
    /// It fills a grid at random and takes clues away one at a time, keeping each removal only if the puzzle still has
    /// one solution, logic still solves it, and it has not become harder than asked. Most grids cannot be dug to the
    /// hardest levels at all, so it starts again with a new grid until one can. If none of `attempts` grids gets
    /// there, the nearest miss is returned, graded as what it is.
    public static func make(_ level: Level, attempts: Int = 400, using rng: inout some RandomNumberGenerator) -> Puzzle {
        var nearest: Puzzle?
        for _ in 0..<attempts {
            let puzzle = dig(SolvedGridFiller.generate(using: &rng), toward: level, &rng)
            if puzzle.level == level { return puzzle }
            if nearest == nil || abs(puzzle.level.rawValue - level.rawValue) < abs(nearest!.level.rawValue - level.rawValue) { nearest = puzzle }
        }
        return nearest!
    }

    public static func make(_ level: Level) -> Puzzle {
        var rng = SystemRandomNumberGenerator()
        return make(level, using: &rng)
    }

    private static func dig(_ solution: [Int], toward level: Level, _ rng: inout some RandomNumberGenerator) -> Puzzle {
        var givens = solution
        var clues = 81
        var reached = Level.beginner
        for index in (0..<81).shuffled(using: &rng) {
            if reached == level && clues <= level.fewestClues { break }
            let digit = givens[index]
            givens[index] = 0
            let board = SolverBoard(givens: givens)
            if BruteForceSolver.countSolutions(board, limit: 2) == 1,
               let grade = Level.grade(LogicalSolver.solve(board).trace, clues: clues - 1), grade <= level {
                clues -= 1
                reached = grade
            } else {
                givens[index] = digit
            }
        }
        return Puzzle(givens: givens, solution: solution, level: reached)
    }
}

/// A small seeded generator, for puzzles that must come out the same every time.
public struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    public init(seed: UInt64) { state = seed }
    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
