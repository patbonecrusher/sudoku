import Foundation

/// Single-digit chain coloring. Builds conjugate-pair chains for a digit and
/// applies two elimination rules:
///  - Rule 2 (color wrap): two same-colored cells see each other -> that
///    color is impossible everywhere in the chain, eliminate the digit there.
///  - Rule 4 (color trap): a cell outside the chain sees both colors -> it
///    can't be the digit either.
func findSimpleColoring(_ board: SolverBoard) -> SolveStep? {
    for d in 1...9 {
        var adjacency: [Int: [Int]] = [:]
        for unit in Units.all {
            let cells = unit.filter { board.values[$0] == 0 && CandidateSet.contains(board.candidates[$0], d) }
            if cells.count == 2 {
                adjacency[cells[0], default: []].append(cells[1])
                adjacency[cells[1], default: []].append(cells[0])
            }
        }
        guard !adjacency.isEmpty else { continue }

        var colorOf: [Int: Int] = [:]
        var visited = Set<Int>()
        for start in adjacency.keys where !visited.contains(start) {
            var queue = [start]
            colorOf[start] = 0
            visited.insert(start)
            var componentNodes = [start]
            while !queue.isEmpty {
                let cur = queue.removeFirst()
                for nb in adjacency[cur, default: []] where !visited.contains(nb) {
                    colorOf[nb] = 1 - colorOf[cur]!
                    visited.insert(nb)
                    queue.append(nb)
                    componentNodes.append(nb)
                }
            }
            guard componentNodes.count >= 4 else { continue }

            for color in [0, 1] {
                let sameColorCells = componentNodes.filter { colorOf[$0] == color }
                var conflictPair: (Int, Int)?
                outer: for i in 0..<sameColorCells.count {
                    for j in (i + 1)..<sameColorCells.count {
                        if Units.peers[sameColorCells[i]].contains(sameColorCells[j]) {
                            conflictPair = (sameColorCells[i], sameColorCells[j])
                            break outer
                        }
                    }
                }
                if conflictPair != nil {
                    let eliminations = sameColorCells.map { (index: $0, digit: d) }
                    return SolveStep(
                        technique: .simpleColoring,
                        message: "Coloring contradiction on \(d): same-colored cells see each other",
                        eliminations: eliminations
                    )
                }
            }

            let colorACells = componentNodes.filter { colorOf[$0] == 0 }
            let colorBCells = componentNodes.filter { colorOf[$0] == 1 }
            for idx in 0..<81 where board.values[idx] == 0 && CandidateSet.contains(board.candidates[idx], d) && !componentNodes.contains(idx) {
                let seesA = colorACells.contains { Units.peers[idx].contains($0) }
                let seesB = colorBCells.contains { Units.peers[idx].contains($0) }
                if seesA && seesB {
                    return SolveStep(
                        technique: .simpleColoring,
                        message: "\(describe(idx)) sees both colors of the \(d) chain",
                        eliminations: [(idx, d)]
                    )
                }
            }
        }
    }
    return nil
}
