import SudokuCore

/// Prepared positions opened with the `-demo <name>` launch argument, for screenshots and testing. The clock stands
/// still in them unless `-demoFrozen NO` is given.
enum Demo {
    /// A medium puzzle the app made: it takes a hidden pair.
    static let puzzle = Puzzle(".......5..751....83..8..9........7..21.98.....3...41..1...3.6.9.86.15..3.4.2....5")!

    /// The same puzzle at five moments: `start`, `midgame` with a few notes, `notes` with every note filled in,
    /// `almost`, two digits from the end, and `solved`. Nil if there is no demo of that name.
    static func game(named name: String) -> Game? {
        var game = Game(puzzle)
        switch name {
        case "start":
            return game
        case "midgame":
            solve(&game, steps: 24)
            // Notes in the first few empty cells, as a player would have left them.
            let board = SolverBoard(givens: game.values)
            for cell in (0..<81).filter({ game.values[$0] == 0 }).prefix(9) {
                for digit in CandidateSet.digits(in: board.candidates[cell]) { game.toggleNote(digit, at: cell) }
            }
            game.elapsed = 372
        case "notes":
            solve(&game, steps: 12)
            game.fillNotes()
            game.elapsed = 185
        case "almost":
            solve(&game, steps: game.emptyCells - 2)
            game.elapsed = 598
        case "solved":
            solve(&game, steps: game.emptyCells)
            game.elapsed = 754
        default:
            return nil
        }
        return game
    }

    /// The picture on the main menu.
    static let preview = game(named: "midgame")!

    /// Enters the next `steps` digits a solver would.
    private static func solve(_ game: inout Game, steps: Int) {
        for _ in 0..<steps {
            guard case .place(let cell, let digit, _, _, _) = game.nextHint() else { return }
            game.place(digit, at: cell)
        }
    }
}
