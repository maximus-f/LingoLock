import XCTest
import WordFramework

final class LingoLockTests: XCTestCase {
    func testInstalledAppAndWidgetContainTheSameVocabulary() throws {
        // The widget runs in its own process. Loading only from the host app
        // would miss a resource that was never copied into the extension.
        let plugins = try XCTUnwrap(Bundle.main.builtInPlugInsURL)
        let widget = try XCTUnwrap(Bundle(url: plugins.appendingPathComponent("LingoLockWidgetExtension.appex")))
        let url = try XCTUnwrap(widget.url(forResource: "words", withExtension: "json"))
        let widgetWords = try JSONDecoder().decode([Word].self, from: Data(contentsOf: url))
        let appWords = WordManager.shared.words

        XCTAssertFalse(appWords.isEmpty)
        XCTAssertEqual(widgetWords.map(\.word), appWords.map(\.word))
        XCTAssertEqual(widgetWords.map(\.definition), appWords.map(\.definition))
    }
}
