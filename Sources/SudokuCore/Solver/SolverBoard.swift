import Foundation

/// A single elimination or placement move, tagged with the technique that found it.
public struct SolveStep: Equatable, Sendable {
    public let technique: Technique
    public let message: String
    public let placements: [(index: Int, digit: Int)]
    public let eliminations: [(index: Int, digit: Int)]

    public init(technique: Technique, message: String, placements: [(index: Int, digit: Int)] = [], eliminations: [(index: Int, digit: Int)] = []) {
        self.technique = technique
        self.message = message
        self.placements = placements
        self.eliminations = eliminations
    }

    public static func == (lhs: SolveStep, rhs: SolveStep) -> Bool {
        lhs.technique == rhs.technique
            && lhs.message == rhs.message
            && lhs.placements.elementsEqual(rhs.placements, by: { $0.index == $1.index && $0.digit == $1.digit })
            && lhs.eliminations.elementsEqual(rhs.eliminations, by: { $0.index == $1.index && $0.digit == $1.digit })
    }
}

/// Lightweight solving board: flat values (0 = empty) plus a live candidate
/// mask per empty cell. Independent of the `Game` the player sees:
/// this is purely for the logical solver and generator.
public struct SolverBoard: Equatable, Sendable {
    public var values: [Int]
    public var candidates: [UInt16]

    public init(givens: [Int]) {
        precondition(givens.count == 81, "Givens must have exactly 81 entries")
        values = givens
        candidates = Array(repeating: UInt16(0), count: 81)
        for i in 0..<81 where values[i] == 0 {
            candidates[i] = CandidateSet.full
        }
        for i in 0..<81 where values[i] != 0 {
            propagate(placing: values[i], at: i)
        }
    }

    public var isSolved: Bool { !values.contains(0) }
    public var isStuck: Bool {
        !isSolved && values.indices.contains { values[$0] == 0 && candidates[$0] == 0 }
    }

    private mutating func propagate(placing digit: Int, at idx: Int) {
        for p in Units.peers[idx] {
            candidates[p] = CandidateSet.removing(digit, from: candidates[p])
        }
    }

    public mutating func place(_ digit: Int, at idx: Int) {
        values[idx] = digit
        candidates[idx] = 0
        propagate(placing: digit, at: idx)
    }

    @discardableResult
    public mutating func eliminate(_ digit: Int, at idx: Int) -> Bool {
        guard values[idx] == 0 else { return false }
        let before = candidates[idx]
        let after = CandidateSet.removing(digit, from: before)
        candidates[idx] = after
        return after != before
    }

    public mutating func apply(_ step: SolveStep) {
        for e in step.eliminations { eliminate(e.digit, at: e.index) }
        for p in step.placements { place(p.digit, at: p.index) }
    }
}
