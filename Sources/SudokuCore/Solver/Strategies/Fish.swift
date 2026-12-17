import Foundation

/// Generalized basic fish (X-Wing size 2, Swordfish size 3, Jellyfish size 4):
/// if a digit's candidates within `size` rows all fall inside the same `size`
/// columns (or vice versa), it can be eliminated from those columns/rows
/// elsewhere on the board.
func findFish(_ board: SolverBoard, size: Int, technique: Technique) -> SolveStep? {
    for d in 1...9 {
        if let step = findFishOriented(board, size: size, digit: d, technique: technique, primary: Units.rows, secondaryIndex: { $0 % 9 }, cellFor: { r, c in r * 9 + c }, primaryLabel: "row", secondaryLabel: "column") {
            return step
        }
        if let step = findFishOriented(board, size: size, digit: d, technique: technique, primary: Units.cols, secondaryIndex: { $0 / 9 }, cellFor: { c, r in r * 9 + c }, primaryLabel: "column", secondaryLabel: "row") {
            return step
        }
    }
    return nil
}

private func findFishOriented(
    _ board: SolverBoard,
    size: Int,
    digit d: Int,
    technique: Technique,
    primary: [[Int]],
    secondaryIndex: (Int) -> Int,
    cellFor: (Int, Int) -> Int,
    primaryLabel: String,
    secondaryLabel: String
) -> SolveStep? {
    let lines: [(line: Int, secondaries: [Int])] = primary.enumerated().compactMap { i, cells in
        let secondaries = cells.filter { board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }.map(secondaryIndex)
        return (1...size).contains(secondaries.count) ? (i, secondaries) : nil
    }
    guard lines.count >= size else { return nil }

    for combo in combinations(lines, size) {
        let secondaryUnion = Set(combo.flatMap { $0.secondaries })
        guard secondaryUnion.count == size else { continue }
        let usedLines = Set(combo.map { $0.line })

        var eliminations: [(index: Int, digit: Int)] = []
        for s in secondaryUnion {
            for l in 0..<9 where !usedLines.contains(l) {
                let idx = cellFor(l, s)
                if board.values[idx] == 0 && CandidateSet.contains(board.candidates[idx], d) {
                    eliminations.append((idx, d))
                }
            }
        }
        if !eliminations.isEmpty {
            let lineNames = usedLines.sorted().map { String($0 + 1) }.joined(separator: ",")
            return SolveStep(
                technique: technique,
                message: "\(technique.name) on \(d): \(primaryLabel)s \(lineNames) lock into \(size) \(secondaryLabel)s",
                eliminations: eliminations
            )
        }
    }
    return nil
}
