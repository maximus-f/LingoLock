import SwiftUI
import WidgetKit
import XCTest
@testable import LingoLock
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

    @MainActor
    func testLockScreenSentencesFitTheCompactRectangle() throws {
        let words = WordManager.shared.words
        XCTAssertFalse(words.isEmpty)
        for word in words {
            // Measure the untruncated height with the same content as ViewThatFits.
            let lesson = LockScreenLesson(word: word, showTranslation: true, compact: true)
                .frame(width: 150)
                .dynamicTypeSize(.large)
            let image = try XCTUnwrap(ImageRenderer(content: lesson).uiImage)
            XCTAssertLessThanOrEqual(image.size.height, 58, word.example)
        }
    }

    @MainActor
    func testLockScreenSamplesWithAndWithoutTheMeaning() throws {
        let word = try XCTUnwrap(WordManager.shared.words.first)
        for translated in [true, false] {
            let face = WordWidgetFace(word: word, family: .accessoryRectangular, showTranslation: translated)
                .frame(width: 160, height: 64)
                .padding(8)
                .foregroundStyle(.white)
                .background(Color(white: 0.12))
            let renderer = ImageRenderer(content: face)
            renderer.scale = 3
            let attachment = XCTAttachment(image: try XCTUnwrap(renderer.uiImage))
            attachment.name = translated ? "Daily word and example" : "Italian only"
            attachment.lifetime = .keepAlways
            add(attachment)
        }
    }

    @MainActor
    func testWidgetLayoutSamples() throws {
        let words = WordManager.shared.words
        let longest = try XCTUnwrap(words.max { $0.word.count < $1.word.count })
        let layouts: [(WidgetFamily, CGFloat, CGFloat)] = [
            (.accessoryRectangular, 150, 58), (.accessoryInline, 190, 24), (.accessoryCircular, 58, 58),
            (.systemSmall, 130, 130), (.systemMedium, 302, 130)
        ]
        // Sample the real SwiftUI content at representative sizes. iOS adds its
        // own font and tint treatments when hosting it on a Lock Screen.
        for (family, width, height) in layouts {
            let face = WordWidgetFace(word: longest, family: family, showTranslation: true)
                .frame(width: width, height: height)
                .padding(8)
                .foregroundStyle(.white)
                .background(Color.pine)
            let renderer = ImageRenderer(content: face)
            renderer.scale = 3
            let image = try XCTUnwrap(renderer.uiImage)
            let attachment = XCTAttachment(image: image)
            attachment.name = "Widget – \(family)"
            attachment.lifetime = .keepAlways
            add(attachment)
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
