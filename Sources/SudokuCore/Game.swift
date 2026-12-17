import Foundation

/// A row, a column or a three-by-three box.
public enum House: String, Codable, Sendable { case row, column, box }

/// The next thing a stuck player could do.
public enum Hint: Equatable, Sendable {
    /// A digit already entered is wrong, so nothing can be worked out until it is put right.
    case mistake(cell: Int)
    /// A cell that can be filled in now.
    /// - `house`: for a hidden single, where the digit has only this one place left.
    /// - `after`: the hardest technique needed to rule the other digits out first, if singles alone do not do it.
    case place(cell: Int, digit: Int, technique: Technique, house: House?, after: Technique?)

    public var cell: Int {
        switch self {
        case .mistake(let cell), .place(let cell, _, _, _, _): cell
        }
    }
}

/// A puzzle being solved: what the player has entered, their notes, and how it is going.
public struct Game: Codable, Equatable, Sendable {
    public let puzzle: Puzzle
    /// The digit in each cell, clues included; 0 is empty.
    public private(set) var values: [Int]
    /// The pencilled notes in each cell: bit `d` is set when digit `d` is noted.
    public private(set) var notes: [UInt16]
    /// Wrong digits entered so far, whether or not they were corrected.
    public private(set) var mistakes = 0
    public private(set) var hints = 0
    /// Seconds spent on the puzzle. Whoever shows the game keeps the clock.
    public var elapsed: TimeInterval = 0

    /// What a cell held before a change, so the change can be undone.
    private struct Before: Codable, Equatable, Sendable {
        var cell: Int, value: Int, notes: UInt16
    }
    private var history: [[Before]] = []

    public init(_ puzzle: Puzzle) {
        self.puzzle = puzzle
        values = puzzle.givens
        notes = Array(repeating: 0, count: 81)
    }

    // MARK: Looking

    public func isGiven(_ cell: Int) -> Bool { puzzle.givens[cell] != 0 }
    public func isWrong(_ cell: Int) -> Bool { values[cell] != 0 && values[cell] != puzzle.solution[cell] }
    /// True when another cell in the same row, column or box holds the same digit.
    public func clashes(_ cell: Int) -> Bool {
        values[cell] != 0 && Units.peers[cell].contains { values[$0] == values[cell] }
    }
    public func hasNote(_ digit: Int, at cell: Int) -> Bool { CandidateSet.contains(notes[cell], digit) }
    public var isSolved: Bool { values == puzzle.solution }
    public var isFull: Bool { !values.contains(0) }
    public var emptyCells: Int { values.count { $0 == 0 } }
    /// How many of a digit are still to be placed.
    public func remaining(_ digit: Int) -> Int { 9 - values.count { $0 == digit } }
    public var canUndo: Bool { !history.isEmpty }

    // MARK: Playing

    /// Enters a digit, or takes it out again if the cell already holds it. Returns false if nothing changed.
    /// - `tidyNotes`: also rub the digit out of the notes in the cell's row, column and box.
    @discardableResult
    public mutating func place(_ digit: Int, at cell: Int, tidyNotes: Bool = true) -> Bool {
        guard (1...9).contains(digit), !isGiven(cell), !isSolved else { return false }
        if values[cell] == digit { return erase(cell) }
        var before = [Before(cell: cell, value: values[cell], notes: notes[cell])]
        values[cell] = digit
        notes[cell] = 0
        if digit != puzzle.solution[cell] {
            mistakes += 1
        } else if tidyNotes {
            for peer in Units.peers[cell] where hasNote(digit, at: peer) {
                before.append(Before(cell: peer, value: values[peer], notes: notes[peer]))
                notes[peer] = CandidateSet.removing(digit, from: notes[peer])
            }
        }
        history.append(before)
        return true
    }

    /// Adds a note to an empty cell, or rubs it out if it is there.
    @discardableResult
    public mutating func toggleNote(_ digit: Int, at cell: Int) -> Bool {
        guard (1...9).contains(digit), values[cell] == 0 else { return false }
        history.append([Before(cell: cell, value: 0, notes: notes[cell])])
        notes[cell] ^= CandidateSet.bit(digit)
        return true
    }

    /// Empties a cell of its digit, or of its notes if it has no digit.
    @discardableResult
    public mutating func erase(_ cell: Int) -> Bool {
        guard !isGiven(cell), !isSolved, values[cell] != 0 || notes[cell] != 0 else { return false }
        history.append([Before(cell: cell, value: values[cell], notes: notes[cell])])
        values[cell] = 0
        notes[cell] = 0
        return true
    }

    /// Takes back the last change. Returns the cell it was made in.
    @discardableResult
    public mutating func undo() -> Int? {
        guard !isSolved, let before = history.popLast() else { return nil }
        for change in before {
            values[change.cell] = change.value
            notes[change.cell] = change.notes
        }
        return before.first?.cell
    }

    /// Notes every digit that does not already appear in the cell's row, column or box, in every empty cell.
    public mutating func fillNotes() {
        let board = SolverBoard(givens: values)
        let before = (0..<81).filter { values[$0] == 0 && notes[$0] != board.candidates[$0] }.map { Before(cell: $0, value: 0, notes: notes[$0]) }
        guard !before.isEmpty else { return }
        for change in before { notes[change.cell] = board.candidates[change.cell] }
        history.append(before)
    }

    /// Back to the clues alone. The clock, the mistakes and the hints carry on.
    public mutating func restart() {
        values = puzzle.givens
        notes = Array(repeating: 0, count: 81)
        history = []
    }

    // MARK: Hints

    /// The easiest next step, counted as a hint taken. Nil once the puzzle is solved.
    public mutating func takeHint() -> Hint? {
        guard let hint = nextHint() else { return nil }
        hints += 1
        return hint
    }

    /// Works out the easiest next step without counting it.
    public func nextHint() -> Hint? {
        if isSolved { return nil }
        if let wrong = (0..<81).first(where: isWrong) { return .mistake(cell: wrong) }
        var board = SolverBoard(givens: values)
        var after: Technique?
        while let step = LogicalSolver.nextStep(for: board) {
            if let placement = step.placements.first {
                return .place(cell: placement.index, digit: placement.digit, technique: step.technique,
                              house: step.technique == .hiddenSingle ? Self.house(of: placement.digit, at: placement.index, in: board) : nil, after: after)
            }
            board.apply(step)
            if after.map({ $0.level < step.technique.level }) ?? true { after = step.technique }
        }
        // Every puzzle made here can be solved by logic, so this is only reached with one from somewhere else.
        guard let cell = values.firstIndex(of: 0) else { return nil }
        return .place(cell: cell, digit: puzzle.solution[cell], technique: .nakedSingle, house: nil, after: nil)
    }

    /// The house in which `cell` is the only place left for `digit`.
    private static func house(of digit: Int, at cell: Int, in board: SolverBoard) -> House? {
        let houses: [(House, [Int])] = [(.box, Units.boxes[Units.boxIndex[cell]]), (.row, Units.rows[cell / 9]), (.column, Units.cols[cell % 9])]
        return houses.first { _, cells in
            cells.allSatisfy { $0 == cell || board.values[$0] != 0 || !CandidateSet.contains(board.candidates[$0], digit) }
        }?.0
    }
}
