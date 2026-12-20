import Foundation

public struct Word: Codable, Identifiable, Hashable, Sendable {
    public let word: String
    public let definition: String
    public let example: String
    public let translation: String

    // Headwords are unique and stay stable when translations or examples change.
    public var id: String { word }

    public init(word: String, definition: String, example: String, translation: String) {
        self.word = word
        self.definition = definition
        self.example = example
        self.translation = translation
    }

    public var url: URL? {
        var components = URLComponents()
        components.scheme = "lingolock"
        components.host = "word"
        components.queryItems = [URLQueryItem(name: "id", value: id)]
        return components.url
    }
}

public struct WordManager: Sendable {
    public static let shared = WordManager(bundle: .main)
    public let words: [Word]

    init(bundle: Bundle) {
        guard let url = bundle.url(forResource: "words", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let deck = try? Self.decode(data) else {
            words = []
            return
        }
        words = deck
    }

    static func decode(_ data: Data) throws -> [Word] {
        let words = try JSONDecoder().decode([Word].self, from: data)
        guard !words.isEmpty, Set(words.map(\.id)).count == words.count,
              words.allSatisfy({ word in
                  [word.word, word.definition, word.example, word.translation].allSatisfy {
                      !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                  }
              }) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return words
    }

    public func word(for url: URL) -> Word? {
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
              parts.scheme == "lingolock", parts.host == "word",
              parts.path.isEmpty, parts.queryItems?.count == 1,
              let item = parts.queryItems?.first, item.name == "id",
              let id = item.value else { return nil }
        return words.first { $0.id == id }
    }
}
