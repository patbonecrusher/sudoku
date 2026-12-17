import Foundation

/// W-Wing: two bivalue cells A, B sharing the same pair {x,y}. If a conjugate
/// (strong) link on x connects a peer of A to a peer of B, then y can be
/// eliminated from any cell that sees both A and B.
func findWWing(_ board: SolverBoard) -> SolveStep? {
    let bivalueCells = (0..<81).filter { board.values[$0] == 0 && CandidateSet.count(board.candidates[$0]) == 2 }
    guard bivalueCells.count >= 2 else { return nil }

    for i in 0..<bivalueCells.count {
        for j in (i + 1)..<bivalueCells.count {
            let a = bivalueCells[i], b = bivalueCells[j]
            guard board.candidates[a] == board.candidates[b] else { continue }
            let digits = CandidateSet.digits(in: board.candidates[a])
            guard digits.count == 2 else { continue }

            for (x, y) in [(digits[0], digits[1]), (digits[1], digits[0])] {
                for unit in Units.all {
                    let xCells = unit.filter { board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], x) }
                    guard xCells.count == 2 else { continue }
                    let c = xCells[0], d = xCells[1]
                    guard c != a, c != b, d != a, d != b else { continue }

                    let linksAB = (Units.peers[c].contains(a) && Units.peers[d].contains(b))
                        || (Units.peers[c].contains(b) && Units.peers[d].contains(a))
                    guard linksAB else { continue }

                    let elimCells = (0..<81).filter { idx in
                        idx != a && idx != b
                            && board.values[idx] == 0
                            && CandidateSet.contains(board.candidates[idx], y)
                            && Units.peers[idx].contains(a)
                            && Units.peers[idx].contains(b)
                    }
                    if !elimCells.isEmpty {
                        return SolveStep(
                            technique: .wWing,
                            message: "W-Wing \(describe(a))/\(describe(b)) linked on \(x) eliminates \(y)",
                            eliminations: elimCells.map { ($0, y) }
                        )
                    }
                }
            }
        }
    }
    return nil
}
