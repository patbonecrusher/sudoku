/// What a logical solve came to.
public struct SolveTrace: Sendable {
    public let solved: Bool
    public let techniques: Set<Technique>
    public let steps: [SolveStep]
}

public enum LogicalSolver {
    /// Easiest first. The solver goes back to the top after every step, so it only reaches for a harder technique
    /// when nothing simpler applies.
    static let strategies: [(SolverBoard) -> SolveStep?] = [
        findNakedSingle,
        findHiddenSingle,
        findPointingCandidates,
        findBoxLineReduction,
        { findNakedSubset($0, size: 2, technique: .nakedPair) },
        { findHiddenSubset($0, size: 2, technique: .hiddenPair) },
        { findNakedSubset($0, size: 3, technique: .nakedTriple) },
        { findHiddenSubset($0, size: 3, technique: .hiddenTriple) },
        { findNakedSubset($0, size: 4, technique: .nakedQuad) },
        { findHiddenSubset($0, size: 4, technique: .hiddenQuad) },
        { findFish($0, size: 2, technique: .xWing) },
        findSimpleColoring,
        { findFish($0, size: 3, technique: .swordfish) },
        findXYWing,
        findWWing,
        findUniqueRectangleType1,
        { findFish($0, size: 4, technique: .jellyfish) },
        findXYChain,
    ]

    /// Solves as far as logic goes, never guessing.
    public static func solve(_ initial: SolverBoard) -> (board: SolverBoard, trace: SolveTrace) {
        var board = initial
        var used = Set<Technique>()
        var steps: [SolveStep] = []
        while !board.isSolved, let step = nextStep(for: board) {
            board.apply(step)
            used.insert(step.technique)
            steps.append(step)
        }
        return (board, SolveTrace(solved: board.isSolved, techniques: used, steps: steps))
    }

    /// The easiest step that makes progress, or nil when the solver is stuck.
    public static func nextStep(for board: SolverBoard) -> SolveStep? {
        for strategy in strategies {
            if let step = strategy(board) { return step }
        }
        return nil
    }
}
