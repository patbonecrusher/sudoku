/// How hard a puzzle is, by the hardest technique needed to solve it without guessing.
public enum Level: Int, Codable, CaseIterable, Identifiable, Comparable, Sendable {
    case beginner = 1, easy, medium, hard, expert

    public var id: Int { rawValue }
    public static func < (a: Level, b: Level) -> Bool { a.rawValue < b.rawValue }

    public var name: String {
        switch self {
        case .beginner: "Beginner"
        case .easy: "Easy"
        case .medium: "Medium"
        case .hard: "Hard"
        case .expert: "Expert"
        }
    }

    /// A puzzle that needs nothing but singles is a beginner's only while it has at least this many clues.
    public static let beginnerClues = 38

    /// The fewest clues the puzzle maker leaves at this level. Fewer clues make a longer puzzle, not a harder one,
    /// so each level stops digging once it has what it needs.
    var fewestClues: Int {
        switch self {
        case .beginner: 40
        case .easy: 32
        case .medium: 28
        case .hard: 26
        case .expert: 24
        }
    }

    /// The level of a puzzle that was solved with these techniques, or nil if logic alone did not solve it.
    public static func grade(_ trace: SolveTrace, clues: Int) -> Level? {
        guard trace.solved else { return nil }
        let hardest = trace.techniques.map(\.level).max() ?? .beginner
        if hardest == .beginner { return clues >= beginnerClues ? .beginner : .easy }
        return hardest
    }
}
