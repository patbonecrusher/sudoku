import XCTest
@testable import SudokuCore

final class StrategyTests: XCTestCase {
    private func emptyBoard() -> SolverBoard {
        SolverBoard(givens: Array(repeating: 0, count: 81))
    }

    private func idx(_ r: Int, _ c: Int) -> Int { r * 9 + c }

    func testNakedSingle() {
        var board = emptyBoard()
        board.candidates[idx(0, 0)] = CandidateSet.bit(5)
        let step = findNakedSingle(board)
        XCTAssertEqual(step?.technique, .nakedSingle)
        XCTAssertEqual(step?.placements.first?.index, idx(0, 0))
        XCTAssertEqual(step?.placements.first?.digit, 5)
    }

    func testHiddenSingle() {
        var board = emptyBoard()
        for c in 0..<9 where c != 3 {
            board.candidates[idx(0, c)] = CandidateSet.removing(7, from: board.candidates[idx(0, c)])
        }
        let step = findHiddenSingle(board)
        XCTAssertEqual(step?.technique, .hiddenSingle)
        XCTAssertEqual(step?.placements.first?.index, idx(0, 3))
        XCTAssertEqual(step?.placements.first?.digit, 7)
    }

    func testPointingCandidates() {
        var board = emptyBoard()
        for c in 0..<3 {
            for r in 1...2 {
                board.candidates[idx(r, c)] = CandidateSet.removing(4, from: board.candidates[idx(r, c)])
            }
        }
        let step = findPointingCandidates(board)
        XCTAssertEqual(step?.technique, .pointingCandidates)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(0, 3) && $0.digit == 4 })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(0, 8) && $0.digit == 4 })
    }

    func testBoxLineReduction() {
        var board = emptyBoard()
        for c in 3..<9 {
            board.candidates[idx(0, c)] = CandidateSet.removing(5, from: board.candidates[idx(0, c)])
        }
        let step = findBoxLineReduction(board)
        XCTAssertEqual(step?.technique, .boxLineReduction)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(1, 0) && $0.digit == 5 })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(2, 2) && $0.digit == 5 })
    }

    func testNakedPair() {
        var board = emptyBoard()
        let mask = CandidateSet.bit(2) | CandidateSet.bit(3)
        board.candidates[idx(0, 0)] = mask
        board.candidates[idx(0, 1)] = mask
        let step = findNakedSubset(board, size: 2, technique: .nakedPair)
        XCTAssertEqual(step?.technique, .nakedPair)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(0, 2) && $0.digit == 2 })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(0, 8) && $0.digit == 3 })
    }

    func testHiddenPair() {
        var board = emptyBoard()
        for c in 0..<9 where c != 4 && c != 5 {
            var m = board.candidates[idx(0, c)]
            m = CandidateSet.removing(6, from: m)
            m = CandidateSet.removing(7, from: m)
            board.candidates[idx(0, c)] = m
        }
        let step = findHiddenSubset(board, size: 2, technique: .hiddenPair)
        XCTAssertEqual(step?.technique, .hiddenPair)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(0, 4) && $0.digit != 6 && $0.digit != 7 })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(0, 5) && $0.digit != 6 && $0.digit != 7 })
        XCTAssertFalse(step!.eliminations.contains { $0.digit == 6 || $0.digit == 7 })
    }

    func testXWing() {
        var board = emptyBoard()
        let d = 9
        for i in 0..<81 { board.candidates[i] = CandidateSet.removing(d, from: board.candidates[i]) }
        for r in [0, 3] {
            board.candidates[idx(r, 2)] = CandidateSet.bit(d)
            board.candidates[idx(r, 6)] = CandidateSet.bit(d)
        }
        // Row 5 has 3 candidate columns for d, so it isn't itself a fish line,
        // but its cells at the locked columns (2, 6) are valid elimination targets.
        board.candidates[idx(5, 2)] = CandidateSet.bit(d)
        board.candidates[idx(5, 4)] = CandidateSet.bit(d)
        board.candidates[idx(5, 6)] = CandidateSet.bit(d)

        let step = findFish(board, size: 2, technique: .xWing)
        XCTAssertEqual(step?.technique, .xWing)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(5, 2) && $0.digit == d })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(5, 6) && $0.digit == d })
        XCTAssertFalse(step!.eliminations.contains { $0.index == idx(5, 4) })
    }

    func testSwordfish() {
        var board = emptyBoard()
        let d = 6
        for i in 0..<81 { board.candidates[i] = CandidateSet.removing(d, from: board.candidates[i]) }
        for r in [0, 3, 6] {
            board.candidates[idx(r, 1)] = CandidateSet.bit(d)
            board.candidates[idx(r, 4)] = CandidateSet.bit(d)
            board.candidates[idx(r, 7)] = CandidateSet.bit(d)
        }
        // Row 8 has 4 candidate columns (outside 1...3), so it's an elimination
        // target row, not a fish line itself.
        board.candidates[idx(8, 1)] = CandidateSet.bit(d)
        board.candidates[idx(8, 3)] = CandidateSet.bit(d)
        board.candidates[idx(8, 4)] = CandidateSet.bit(d)
        board.candidates[idx(8, 7)] = CandidateSet.bit(d)

        let step = findFish(board, size: 3, technique: .swordfish)
        XCTAssertEqual(step?.technique, .swordfish)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(8, 1) && $0.digit == d })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(8, 4) && $0.digit == d })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(8, 7) && $0.digit == d })
        XCTAssertFalse(step!.eliminations.contains { $0.index == idx(8, 3) })
    }

    func testXYWing() {
        var board = emptyBoard()
        board.candidates[idx(0, 0)] = CandidateSet.bit(1) | CandidateSet.bit(2) // pivot {1,2}
        board.candidates[idx(0, 4)] = CandidateSet.bit(1) | CandidateSet.bit(3) // wing1 {1,3}
        board.candidates[idx(4, 0)] = CandidateSet.bit(2) | CandidateSet.bit(3) // wing2 {2,3}

        let step = findXYWing(board)
        XCTAssertEqual(step?.technique, .xyWing)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(4, 4) && $0.digit == 3 })
    }

    func testWWing() {
        var board = emptyBoard()
        let a = idx(0, 0), b = idx(8, 8)
        let mask = CandidateSet.bit(4) | CandidateSet.bit(5)
        board.candidates[a] = mask
        board.candidates[b] = mask
        // Row 3: digit 4 confined to col 0 (peer of A) and col 8 (peer of B) -- the strong link.
        for c in 1...7 {
            board.candidates[idx(3, c)] = CandidateSet.removing(4, from: board.candidates[idx(3, c)])
        }

        let step = findWWing(board)
        XCTAssertEqual(step?.technique, .wWing)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(0, 8) && $0.digit == 5 })
    }

    func testUniqueRectangleType1() {
        var board = emptyBoard()
        let mask67 = CandidateSet.bit(6) | CandidateSet.bit(7)
        let mask678 = mask67 | CandidateSet.bit(8)
        board.candidates[idx(0, 0)] = mask67
        board.candidates[idx(0, 3)] = mask67
        board.candidates[idx(1, 0)] = mask67
        board.candidates[idx(1, 3)] = mask678

        let step = findUniqueRectangleType1(board)
        XCTAssertEqual(step?.technique, .uniqueRectangle)
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(1, 3) && $0.digit == 6 })
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(1, 3) && $0.digit == 7 })
    }

    func testSimpleColoring() {
        var board = emptyBoard()
        let d = 8
        for c in 0..<9 where c != 0 && c != 5 {
            board.candidates[idx(0, c)] = CandidateSet.removing(d, from: board.candidates[idx(0, c)])
        }
        for r in 0..<9 where r != 0 && r != 6 {
            board.candidates[idx(r, 5)] = CandidateSet.removing(d, from: board.candidates[idx(r, 5)])
        }
        for c in 0..<9 where c != 5 && c != 0 {
            board.candidates[idx(6, c)] = CandidateSet.removing(d, from: board.candidates[idx(6, c)])
        }

        let step = findSimpleColoring(board)
        XCTAssertEqual(step?.technique, .simpleColoring)
        // Every untouched column-0 cell sees both chain colors via A and D;
        // the scan finds the lowest-index one first: row 1.
        XCTAssertTrue(step!.eliminations.contains { $0.index == idx(1, 0) && $0.digit == d })
    }
}
