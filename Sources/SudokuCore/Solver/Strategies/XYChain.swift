import Foundation

/// XY-Chain: a chain of bivalue cells linked through shared candidates.
/// Starting at cell A={a1,a2} assuming a1 false forces a2 true there, which
/// (since the next chain cell is a peer containing a2) forces that cell's
/// other digit true, and so on. If the chain's final cell's forced digit
/// equals a1, then a1 can be eliminated from any cell seeing both ends.
func findXYChain(_ board: SolverBoard) -> SolveStep? {
    let bivalueCells = (0..<81).filter { board.values[$0] == 0 && CandidateSet.count(board.candidates[$0]) == 2 }
    guard bivalueCells.count >= 3 else { return nil }
    let maxDepth = 7

    for start in bivalueCells {
        let digits = CandidateSet.digits(in: board.candidates[start])
        guard digits.count == 2 else { continue }
        for a1 in digits {
            guard let a2 = digits.first(where: { $0 != a1 }) else { continue }
            var visited = Set<Int>([start])
            if let result = xyChainDFS(board, current: start, forcedDigit: a2, target: a1, startCell: start, visited: &visited, depth: 1, maxDepth: maxDepth) {
                return result
            }
        }
    }
    return nil
}

private func xyChainDFS(
    _ board: SolverBoard,
    current: Int,
    forcedDigit: Int,
    target: Int,
    startCell: Int,
    visited: inout Set<Int>,
    depth: Int,
    maxDepth: Int
) -> SolveStep? {
    guard depth < maxDepth else { return nil }

    for next in Units.peers[current] {
        guard next != startCell, !visited.contains(next) else { continue }
        guard board.values[next] == 0, CandidateSet.count(board.candidates[next]) == 2 else { continue }
        let nextDigits = CandidateSet.digits(in: board.candidates[next])
        guard nextDigits.contains(forcedDigit), let otherDigit = nextDigits.first(where: { $0 != forcedDigit }) else { continue }

        if depth >= 2, otherDigit == target {
            let elimCells = (0..<81).filter { idx in
                idx != startCell && idx != next
                    && board.values[idx] == 0
                    && CandidateSet.contains(board.candidates[idx], target)
                    && Units.peers[idx].contains(startCell)
                    && Units.peers[idx].contains(next)
            }
            if !elimCells.isEmpty {
                return SolveStep(
                    technique: .xyChain,
                    message: "XY-Chain \(describe(startCell))...\(describe(next)) eliminates \(target)",
                    eliminations: elimCells.map { ($0, target) }
                )
            }
        }

        visited.insert(next)
        if let result = xyChainDFS(board, current: next, forcedDigit: otherDigit, target: target, startCell: startCell, visited: &visited, depth: depth + 1, maxDepth: maxDepth) {
            return result
        }
        visited.remove(next)
    }
    return nil
}
