import XCTest

/// Finishes a puzzle by touch from a prepared position two digits from the end, using everything on the way: hints,
/// a wrong digit, undo, notes and erase.
final class PlayTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launch(_ arguments: String...) {
        app.launchArguments = arguments + ["-demoLandscape", "NO"]
        app.launch()
    }

    private var selectedCell: XCUIElement {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'cell-' AND selected == true")).firstMatch
    }

    private func waitForValue(_ element: XCUIElement, _ value: String, file: StaticString = #filePath, line: UInt = #line) {
        let found = expectation(for: NSPredicate(format: "value == %@", value), evaluatedWith: element)
        XCTAssertEqual(XCTWaiter().wait(for: [found], timeout: 5), .completed, "\(element.label) is \(element.value ?? "nil"), not \(value)", file: file, line: line)
    }

    /// Asks for a hint and returns the digit it names. With so few cells left, every hint reads "… can only be 7."
    private func hintedDigit(file: StaticString = #filePath, line: UInt = #line) -> Int {
        app.buttons["Hint"].tap()
        let hint = app.staticTexts["hint"]
        XCTAssertTrue(hint.waitForExistence(timeout: 5), file: file, line: line)
        let digit = hint.label.split(whereSeparator: { !$0.isNumber }).last.flatMap { Int($0) } ?? 0
        XCTAssertTrue((1...9).contains(digit), hint.label, file: file, line: line)
        return digit
    }

    func testFinishingAPuzzle() {
        launch("-demo", "almost", "-markMistakes", "YES")
        let toGo = app.otherElements["to-go"], mistakes = app.otherElements["mistakes"], hints = app.otherElements["hints"]
        XCTAssertTrue(app.buttons["cell-0"].waitForExistence(timeout: 10))
        waitForValue(toGo, "2")
        XCTAssertFalse(app.buttons["digit-1"].isEnabled, "no cell is chosen yet")

        // A hint chooses the cell and names the digit.
        let digit = hintedDigit()
        waitForValue(hints, "1")
        let cell = selectedCell
        XCTAssertTrue(cell.exists)
        XCTAssertFalse(app.buttons["Hint"].isEnabled)

        // A wrong digit is marked and counted, and undo takes it back. (Skipped if the right one is the only key left.)
        if let wrong = (1...9).first(where: { $0 != digit && app.buttons["digit-\($0)"].isEnabled }) {
            app.buttons["digit-\(wrong)"].tap()
            waitForValue(cell, "\(wrong), wrong")
            waitForValue(mistakes, "1")
            waitForValue(toGo, "1")
            app.buttons["undo"].tap()
            waitForValue(cell, "empty")
            waitForValue(toGo, "2")
        }

        // Notes go in and out without filling the cell.
        app.buttons["notes"].tap()
        waitForValue(app.buttons["notes"], "on")
        app.buttons["digit-\(digit)"].tap()
        waitForValue(cell, "notes \(digit)")
        waitForValue(toGo, "2")
        app.buttons["erase"].tap()
        waitForValue(cell, "empty")
        app.buttons["notes"].tap()
        waitForValue(app.buttons["notes"], "off")

        // The right digit, and then the last one.
        app.buttons["digit-\(digit)"].tap()
        waitForValue(cell, "\(digit)")
        waitForValue(toGo, "1")
        app.buttons["digit-\(hintedDigit())"].tap()

        XCTAssertTrue(app.staticTexts["result-title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["result-detail"].label.contains("Medium"), app.staticTexts["result-detail"].label)

        // A solved puzzle is not there to go back to, and its time is in the statistics.
        app.buttons["result-menu"].tap()
        XCTAssertTrue(app.buttons["New Puzzle"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Continue Puzzle"].exists)
        app.buttons["Stats"].tap()
        XCTAssertTrue(app.staticTexts["Best time"].waitForExistence(timeout: 5))
    }

    /// A first puzzle opens on the how-to-play page, and the menu brings it back.
    func testHowToPlayIsOfferedOnce() {
        launch("-seenHowToPlay", "NO", "-level", "5")
        app.buttons["New Puzzle"].tap()
        app.buttons["Play"].tap()
        XCTAssertTrue(app.navigationBars["How to Play"].waitForExistence(timeout: 15))
        XCTAssertEqual(app.buttons["help-done"].label, "Skip")
        app.buttons["help-done"].tap()
        // The puzzle is of the level asked for.
        XCTAssertTrue(app.buttons["cell-0"].waitForExistence(timeout: 5))
        let title = app.descendants(matching: .any)["title"]
        XCTAssertTrue(title.label.hasPrefix("Expert"), title.label)

        app.buttons["Menu"].tap()
        app.buttons["How to Play"].tap()
        XCTAssertTrue(app.navigationBars["How to Play"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["help-done"].label, "Done")
        app.buttons["help-done"].tap()

        // Leaving keeps the puzzle, with what was entered.
        app.buttons["cell-0"].tap()
        app.buttons["Menu"].tap()
        app.buttons["Fill In Notes"].tap()
        app.buttons["Menu"].tap()
        app.buttons["Main Menu"].tap()
        XCTAssertTrue(app.buttons["Continue Puzzle"].waitForExistence(timeout: 5))
        app.buttons["Continue Puzzle"].tap()
        XCTAssertTrue(app.buttons["undo"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["undo"].isEnabled)
    }
}
