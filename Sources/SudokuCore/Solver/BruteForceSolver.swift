import Foundation

/// Pure backtracking solver used only to verify solution uniqueness during
/// puzzle generation — never used to grade difficulty (that's `LogicalSolver`'s job).
public enum BruteForceSolver {
    public static func hasUniqueSolution(_ givens: [Int]) -> Bool {
        countSolutions(SolverBoard(givens: givens), limit: 2) == 1
    }

    public static func countSolutions(_ board: SolverBoard, limit: Int) -> Int {
        var count = 0
        var working = board
        countHelper(&working, limit: limit, count: &count)
        return count
    }

    private static func countHelper(_ board: inout SolverBoard, limit: Int, count: inout Int) {
        guard count < limit else { return }

        var bestIdx = -1
        var bestCount = 10
        for i in 0..<81 where board.values[i] == 0 {
            let c = CandidateSet.count(board.candidates[i])
            if c == 0 { return }
            if c < bestCount {
                bestCount = c
                bestIdx = i
                if c == 1 { break }
            }
        }

        guard bestIdx != -1 else {
            count += 1
            return
        }

        for d in CandidateSet.digits(in: board.candidates[bestIdx]) {
            guard count < limit else { return }
            var next = board
            next.place(d, at: bestIdx)
            countHelper(&next, limit: limit, count: &count)
        }
    }
}
