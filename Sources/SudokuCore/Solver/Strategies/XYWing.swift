import Foundation

/// XY-Wing: pivot cell {x,y}, wing1 {x,z} and wing2 {y,z} each sharing a unit
/// with the pivot. Any cell seeing both wings cannot be z.
func findXYWing(_ board: SolverBoard) -> SolveStep? {
    let bivalueCells = Set((0..<81).filter { board.values[$0] == 0 && CandidateSet.count(board.candidates[$0]) == 2 })

    for pivot in bivalueCells {
        let pivotDigits = CandidateSet.digits(in: board.candidates[pivot])
        guard pivotDigits.count == 2 else { continue }
        let x = pivotDigits[0], y = pivotDigits[1]
        let pivotPeers = Units.peers[pivot].filter { bivalueCells.contains($0) }

        for w1 in pivotPeers {
            let w1Digits = Set(CandidateSet.digits(in: board.candidates[w1]))
            guard w1Digits.contains(x), !w1Digits.contains(y), let z = w1Digits.subtracting([x]).first else { continue }

            for w2 in pivotPeers where w2 != w1 {
                let w2Digits = Set(CandidateSet.digits(in: board.candidates[w2]))
                guard w2Digits.contains(y), !w2Digits.contains(x), w2Digits.contains(z) else { continue }

                let elimCells = (0..<81).filter { idx in
                    idx != pivot && idx != w1 && idx != w2
                        && board.values[idx] == 0
                        && CandidateSet.contains(board.candidates[idx], z)
                        && Units.peers[idx].contains(w1)
                        && Units.peers[idx].contains(w2)
                }
                if !elimCells.isEmpty {
                    return SolveStep(
                        technique: .xyWing,
                        message: "XY-Wing pivot \(describe(pivot)) wings \(describe(w1))/\(describe(w2)) eliminates \(z)",
                        eliminations: elimCells.map { ($0, z) }
                    )
                }
            }
        }
    }
    return nil
}
