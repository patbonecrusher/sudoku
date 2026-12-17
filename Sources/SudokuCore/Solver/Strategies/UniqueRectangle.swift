import Foundation

/// Unique Rectangle Type 1: a 2x2 rectangle spanning exactly two boxes where
/// three corners share an identical bivalue candidate pair {x,y} and the
/// fourth corner is a superset — the deadly pattern forces the fourth corner
/// to actually be {x,y} too (else the puzzle would have two solutions), so
/// x and y can be eliminated from it, leaving its extra candidates.
func findUniqueRectangleType1(_ board: SolverBoard) -> SolveStep? {
    for r1 in 0..<9 {
        for r2 in (r1 + 1)..<9 {
            for c1 in 0..<9 {
                for c2 in (c1 + 1)..<9 {
                    let idx = [r1 * 9 + c1, r1 * 9 + c2, r2 * 9 + c1, r2 * 9 + c2]
                    guard Set(idx.map { Units.boxIndex[$0] }).count == 2 else { continue }
                    guard idx.allSatisfy({ board.values[$0] == 0 }) else { continue }

                    let masks = idx.map { board.candidates[$0] }
                    for tri in combinations(Array(0..<4), 3) {
                        let m0 = masks[tri[0]], m1 = masks[tri[1]], m2 = masks[tri[2]]
                        guard m0 == m1, m1 == m2, CandidateSet.count(m0) == 2 else { continue }
                        guard let fourth = Set(0..<4).subtracting(tri).first else { continue }
                        let fourthMask = masks[fourth]
                        guard (fourthMask & m0) == m0, fourthMask != m0 else { continue }

                        let cellIdx = idx[fourth]
                        let pairDigits = CandidateSet.digits(in: m0)
                        let eliminations = pairDigits
                            .filter { CandidateSet.contains(board.candidates[cellIdx], $0) }
                            .map { (index: cellIdx, digit: $0) }
                        if !eliminations.isEmpty {
                            return SolveStep(
                                technique: .uniqueRectangle,
                                message: "Unique Rectangle on {\(pairDigits.map(String.init).joined(separator: ","))} forces \(describe(cellIdx))",
                                eliminations: eliminations
                            )
                        }
                    }
                }
            }
        }
    }
    return nil
}
