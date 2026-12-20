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

        XCTAssertGreaterThanOrEqual(appWords.count, 120)
        XCTAssertEqual(widgetWords, appWords)
    }

    func testWordLinksRoundTripThroughTheInstalledDeck() throws {
        let manager = WordManager.shared
        let types = try XCTUnwrap(Bundle.main.infoDictionary?["CFBundleURLTypes"] as? [[String: Any]])
        let schemes = types.compactMap { $0["CFBundleURLSchemes"] as? [String] }.flatMap { $0 }
        XCTAssertTrue(schemes.contains("lingolock"))
        for word in manager.words {
            let url = try XCTUnwrap(word.url)
            XCTAssertEqual(manager.word(for: url), word)
        }
        for link in ["https://word?id=oggi", "lingolock://word?id=unknown", "lingolock://word?id=oggi&id=pronto"] {
            let url = try XCTUnwrap(URL(string: link))
            XCTAssertNil(manager.word(for: url))
        }
    }

    func testAppGroupIsAvailableForSharingTheStudyPlan() {
        XCTAssertNotNil(FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.me.perotin.LingoLock"
        ))
        let current = StudyStore.shared.load()
        XCTAssertEqual(current, StudyStore.shared.load())
    }
}
