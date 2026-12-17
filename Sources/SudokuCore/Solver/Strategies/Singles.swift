import Foundation

func findNakedSingle(_ board: SolverBoard) -> SolveStep? {
    for i in 0..<81 where board.values[i] == 0 {
        let mask = board.candidates[i]
        if CandidateSet.count(mask) == 1, let d = CandidateSet.digits(in: mask).first {
            return SolveStep(
                technique: .nakedSingle,
                message: "\(describe(i)) only allows \(d)",
                placements: [(i, d)]
            )
        }
    }
    return nil
}

func findHiddenSingle(_ board: SolverBoard) -> SolveStep? {
    for unit in Units.all {
        for d in 1...9 {
            let cells = unit.filter { board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }
            if cells.count == 1 {
                return SolveStep(
                    technique: .hiddenSingle,
                    message: "\(d) can only go in \(describe(cells[0])) within this unit",
                    placements: [(cells[0], d)]
                )
            }
        }
    }
    return nil
}
