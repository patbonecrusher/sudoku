import Foundation

/// Pointing pairs/triples: if all candidates for a digit within a box lie in a
/// single row or column, that digit can be eliminated from the rest of that
/// row/column outside the box.
func findPointingCandidates(_ board: SolverBoard) -> SolveStep? {
    for b in 0..<9 {
        let boxCells = Units.boxes[b]
        for d in 1...9 {
            let cands = boxCells.filter { board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }
            guard cands.count >= 2 else { continue }

            let rows = Set(cands.map { $0 / 9 })
            if rows.count == 1, let r = rows.first {
                let elim = Units.rows[r].filter { !boxCells.contains($0) && board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }
                if !elim.isEmpty {
                    return SolveStep(
                        technique: .pointingCandidates,
                        message: "\(d) is confined to row \(r + 1) within box \(b + 1)",
                        eliminations: elim.map { ($0, d) }
                    )
                }
            }

            let cols = Set(cands.map { $0 % 9 })
            if cols.count == 1, let c = cols.first {
                let elim = Units.cols[c].filter { !boxCells.contains($0) && board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }
                if !elim.isEmpty {
                    return SolveStep(
                        technique: .pointingCandidates,
                        message: "\(d) is confined to column \(c + 1) within box \(b + 1)",
                        eliminations: elim.map { ($0, d) }
                    )
                }
            }
        }
    }
    return nil
}

/// Box/line reduction: if all candidates for a digit within a row or column
/// lie in a single box, that digit can be eliminated from the rest of the box.
func findBoxLineReduction(_ board: SolverBoard) -> SolveStep? {
    for line in Units.rows + Units.cols {
        for d in 1...9 {
            let cands = line.filter { board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }
            guard cands.count >= 2 else { continue }
            let boxes = Set(cands.map { Units.boxIndex[$0] })
            guard boxes.count == 1, let b = boxes.first else { continue }
            let elim = Units.boxes[b].filter { !line.contains($0) && board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }
            if !elim.isEmpty {
                return SolveStep(
                    technique: .boxLineReduction,
                    message: "\(d) in this line is confined to box \(b + 1)",
                    eliminations: elim.map { ($0, d) }
                )
            }
        }
    }
    return nil
}
