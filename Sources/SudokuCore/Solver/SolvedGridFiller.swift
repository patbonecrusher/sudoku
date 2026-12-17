/// Fills a whole grid at random: each empty cell tries the digits that still fit in a random order.
enum SolvedGridFiller {
    static func generate(using rng: inout some RandomNumberGenerator) -> [Int] {
        var board = SolverBoard(givens: Array(repeating: 0, count: 81))
        _ = fill(&board, &rng)
        return board.values
    }

    private static func fill(_ board: inout SolverBoard, _ rng: inout some RandomNumberGenerator) -> Bool {
        guard let index = (0..<81).first(where: { board.values[$0] == 0 }) else { return true }
        for digit in CandidateSet.digits(in: board.candidates[index]).shuffled(using: &rng) {
            var next = board
            next.place(digit, at: index)
            if fill(&next, &rng) {
                board = next
                return true
            }
        }
        return false
    }
}
