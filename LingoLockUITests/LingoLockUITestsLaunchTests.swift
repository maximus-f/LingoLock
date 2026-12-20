import XCTest

final class LingoLockUITestsLaunchTests: XCTestCase {
    @MainActor
    func testWidgetSetup() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()
        let guide = app.buttons["openWidgetGuide"]
        XCTAssertTrue(guide.waitForExistence(timeout: 10))
        attachScreen(app, name: "Study")
        guide.tap()
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 5))
        attachScreen(app, name: "Widget guide")
        done.tap()
        XCTAssertTrue(guide.waitForExistence(timeout: 5))
    }

    @MainActor
    func testWidgetOpensTheExactWord() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        let url = try XCTUnwrap(URL(string: "lingolock://word?id=il%20pane"))
        app.open(url)
        let title = app.staticTexts["wordTitle"]
        let isBread = NSPredicate(format: "label == %@", "il pane")
        let expectedWord = XCTNSPredicateExpectation(predicate: isBread, object: title)
        wait(for: [expectedWord], timeout: 10)
        XCTAssertEqual(app.staticTexts["definition"].label, "bread")
    }

    @MainActor
    private func attachScreen(_ app: XCUIApplication, name: String) {
        let image = XCTAttachment(screenshot: app.screenshot())
        image.name = name
        image.lifetime = .keepAlways
        add(image)
    }
}
