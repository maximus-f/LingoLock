import SwiftUI
import WidgetKit
import WordFramework

struct WordEntry: TimelineEntry {
    let date: Date
    let word: Word
    let showTranslation: Bool

    static let sample = Word(
        word: "la sfida", definition: "challenge",
        example: "La mia sfida è parlare solo in italiano.",
        translation: "My challenge is to speak only Italian."
    )
}

struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WordEntry {
        WordEntry(date: .now, word: WordEntry.sample, showTranslation: true)
    }

    func snapshot(for configuration: ConfigurationAppIntent, in context: Context) async -> WordEntry {
        let now = Date()
        let word = context.isPreview ? nil : StudyStore.shared.load().word(at: now, in: WordManager.shared.words)
        return WordEntry(date: now, word: word ?? WordEntry.sample, showTranslation: configuration.showTranslation)
    }

    func timeline(for configuration: ConfigurationAppIntent, in context: Context) async -> Timeline<WordEntry> {
        let now = Date()
        let dates = StudyPlan.timelineDates(from: now)
        let plan = StudyStore.shared.load()
        let words = WordManager.shared.words
        let entries = dates.map { date in
            WordEntry(date: date, word: plan.word(at: date, in: words) ?? WordEntry.sample,
                      showTranslation: configuration.showTranslation)
        }
        // Keep another day of entries ready if iOS delays the reload.
        return Timeline(entries: entries, policy: .after(now.addingTimeInterval(24 * 3_600)))
    }
}

struct WordWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WordEntry

    var body: some View {
        content
            .widgetURL(entry.word.url)
            .containerBackground(for: .widget) {
                Color(red: 0.06, green: 0.25, blue: 0.22)
            }
    }

    @ViewBuilder private var content: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 1) {
                Text(entry.word.word)
                    .font(.headline)
                    .lineLimit(entry.showTranslation ? 1 : 2)
                if entry.showTranslation {
                    Text(entry.word.definition)
                        .font(.subheadline)
                        .lineLimit(1)
                }
            }
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .leading)
        case .accessoryInline:
            Text(entry.showTranslation ? "\(entry.word.word) · \(entry.word.definition)" : entry.word.word)
        case .accessoryCircular:
            Text(entry.word.word)
                .font(.caption.bold())
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
        default:
            VStack(alignment: .leading, spacing: 4) {
                Label("Italian", systemImage: "lock.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 4)
                Text(entry.word.word)
                    .font(.system(family == .systemSmall ? .title2 : .largeTitle,
                                  design: .serif, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                if entry.showTranslation {
                    Text(entry.word.definition)
                        .font(.subheadline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer(minLength: 0)
                if family == .systemMedium {
                    Text(entry.word.example)
                        .font(.footnote.italic())
                        .lineLimit(2)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct LingoLockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "LingoLockWidget", intent: ConfigurationAppIntent.self, provider: Provider()) {
            WordWidgetView(entry: $0)
        }
        .configurationDisplayName("Italian word")
        .description("Review one word at a time. Tap to hear it and practice.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline, .accessoryCircular, .systemSmall, .systemMedium])
    }
}

#Preview(as: .accessoryRectangular) {
    LingoLockWidget()
} timeline: {
    WordEntry(date: .now, word: WordEntry.sample, showTranslation: true)
}
