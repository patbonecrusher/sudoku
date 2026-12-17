import Foundation

/// Naked subset: `size` cells in a unit whose combined candidates number
/// exactly `size` digits — those digits can be eliminated from every other
/// cell in the unit.
func findNakedSubset(_ board: SolverBoard, size: Int, technique: Technique) -> SolveStep? {
    for unit in Units.all {
        let empties = unit.filter { board.values[$0] == 0 }
        guard empties.count > size else { continue }
        for combo in combinations(empties, size) {
            let unionMask = combo.reduce(UInt16(0)) { $0 | board.candidates[$1] }
            guard CandidateSet.count(unionMask) == size else { continue }

            let others = unit.filter { !combo.contains($0) }
            var eliminations: [(index: Int, digit: Int)] = []
            for cell in others {
                for d in CandidateSet.digits(in: unionMask) where CandidateSet.contains(board.candidates[cell], d) {
                    eliminations.append((cell, d))
                }
            }
            if !eliminations.isEmpty {
                let digits = CandidateSet.digits(in: unionMask).map(String.init).joined(separator: ",")
                return SolveStep(
                    technique: technique,
                    message: "Naked subset {\(digits)} in \(combo.map(describe).joined(separator: " "))",
                    eliminations: eliminations
                )
            }
        }
    }
    return nil
}

/// Hidden subset: `size` digits confined to exactly `size` cells within a
/// unit — every other candidate can be eliminated from those cells.
func findHiddenSubset(_ board: SolverBoard, size: Int, technique: Technique) -> SolveStep? {
    for unit in Units.all {
        let empties = unit.filter { board.values[$0] == 0 }
        guard empties.count > size else { continue }
        for digitsCombo in combinations(Array(1...9), size) {
            var posUnion = Set<Int>()
            var everyDigitHasAPosition = true
            for d in digitsCombo {
                let positions = empties.filter { CandidateSet.contains(board.candidates[$0], d) }
                // A digit already placed elsewhere (or otherwise with no live
                // candidate in this unit) isn't part of a real hidden subset —
                // without this check it could silently "ride along" with a
                // genuinely-confined digit whenever the union size happens to
                // match, producing an invalid elimination.
                guard !positions.isEmpty else { everyDigitHasAPosition = false; break }
                posUnion.formUnion(positions)
            }
            guard everyDigitHasAPosition, posUnion.count == size else { continue }

            var eliminations: [(index: Int, digit: Int)] = []
            for cell in posUnion {
                for d in 1...9 where !digitsCombo.contains(d) && CandidateSet.contains(board.candidates[cell], d) {
                    eliminations.append((cell, d))
                }
            }
            if !eliminations.isEmpty {
                let digits = digitsCombo.map(String.init).joined(separator: ",")
                return SolveStep(
                    technique: technique,
                    message: "Hidden subset {\(digits)} confined to \(posUnion.map(describe).joined(separator: " "))",
                    eliminations: eliminations
                )
            }
        }
    }
    return nil
}
