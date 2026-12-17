/// Every solving technique the engine knows, easiest first.
public enum Technique: String, Codable, CaseIterable, Sendable {
    case nakedSingle, hiddenSingle
    case pointingCandidates, boxLineReduction
    case nakedPair, hiddenPair, nakedTriple, hiddenTriple, nakedQuad, hiddenQuad
    case xWing, simpleColoring, swordfish, xyWing
    case wWing, uniqueRectangle, jellyfish, xyChain

    /// The easiest level whose puzzles may need this technique. Singles are sorted further by how many clues there
    /// are: see `Level.grade`.
    public var level: Level {
        switch self {
        case .nakedSingle, .hiddenSingle: .beginner
        case .pointingCandidates, .boxLineReduction: .easy
        case .nakedPair, .hiddenPair, .nakedTriple, .hiddenTriple, .nakedQuad, .hiddenQuad: .medium
        case .xWing, .simpleColoring, .swordfish, .xyWing: .hard
        case .wWing, .uniqueRectangle, .jellyfish, .xyChain: .expert
        }
    }

    public var name: String {
        switch self {
        case .nakedSingle: "Naked single"
        case .hiddenSingle: "Hidden single"
        case .pointingCandidates: "Pointing candidates"
        case .boxLineReduction: "Box-line reduction"
        case .nakedPair: "Naked pair"
        case .hiddenPair: "Hidden pair"
        case .nakedTriple: "Naked triple"
        case .hiddenTriple: "Hidden triple"
        case .nakedQuad: "Naked quad"
        case .hiddenQuad: "Hidden quad"
        case .xWing: "X-wing"
        case .simpleColoring: "Simple coloring"
        case .swordfish: "Swordfish"
        case .xyWing: "XY-wing"
        case .wWing: "W-wing"
        case .uniqueRectangle: "Unique rectangle"
        case .jellyfish: "Jellyfish"
        case .xyChain: "XY-chain"
        }
    }
}
