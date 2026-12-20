import SwiftUI
import WidgetKit
import WordFramework

private extension WordFrequency {
    var title: String {
        switch self {
        case .daily: "Daily"
        case .hourlyReview: "Hourly review"
        default: "Every \(rawValue) hours"
        }
    }
}

struct ContentView: View {
    private enum Sheet: String, Identifiable {
        case vocabulary, guide
        var id: String { rawValue }
    }

    // Only the featured card follows the clock. A review or a word opened
    // from the library stays put while someone is studying it.
    private enum Card: Equatable {
        case featured
        case prompt(Word)
        case detail(Word)
        case finished

        var hidesAnswer: Bool {
            if case .prompt = self { return true }
            return false
        }
    }

    private let words = WordManager.shared.words
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var plan = StudyStore.shared.load()
    @State private var card = Card.featured
    @State private var lastRated: Word?
    @State private var sheet: Sheet?
    @State private var saveFailed = false

    var body: some View {
        TimelineView(.everyMinute) { context in
            let featured = plan.word(at: context.date, in: words)
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: 18) {
                        header
                        if let lastRated, let due = plan.nextReview(for: lastRated) {
                            Label("Review “\(lastRated.word)” \(due.formatted(.relative(presentation: .named)))",
                                  systemImage: "checkmark.circle.fill")
                                .font(.subheadline)
                                .foregroundStyle(Color.mutedInk)
                                .accessibilityIdentifier("reviewStatus")
                        }
                        switch card {
                        case .featured:
                            if let featured {
                                lesson(for: featured)
                            } else {
                                ContentUnavailableView("Vocabulary unavailable", systemImage: "book.closed",
                                                       description: Text("The Italian word list could not be loaded."))
                            }
                        case .detail(let word), .prompt(let word):
                            lesson(for: word)
                        case .finished:
                            ContentUnavailableView("All caught up", systemImage: "checkmark.seal",
                                                   description: Text("You’ve reviewed every word due right now."))
                        }
                        footer
                    }
                    .frame(maxWidth: 540, minHeight: max(0, min(geometry.size.height - 32, 800)))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .foregroundStyle(Color.ink)
        .background(Color.paper.ignoresSafeArea())
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .vocabulary:
                VocabularySheet(words: words, plan: plan) { word in
                    self.sheet = nil
                    select(.detail(word))
                }
            case .guide:
                WidgetGuide(word: plan.word(at: .now, in: words))
            }
        }
        .onOpenURL { url in
            guard let word = WordManager.shared.word(for: url) else { return }
            sheet = nil
            plan = StudyStore.shared.load()
            select(word == plan.word(at: .now, in: words) ? .featured : .detail(word))
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { plan = StudyStore.shared.load() }
        }
        .alert("Couldn’t save changes", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your schedule hasn’t changed. Please try again.")
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.title3)
                .foregroundStyle(Color.terracotta)
                .accessibilityHidden(true)
            Text("LingoLock")
                .font(.system(.title2, design: .serif, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 4)
            Button {
                sheet = .vocabulary
            } label: {
                ViewThatFits(in: .horizontal) {
                    Label("Vocabulary", systemImage: "books.vertical")
                        .fixedSize()
                    Image(systemName: "books.vertical")
                }
                .font(.subheadline.weight(.semibold))
                .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel("Vocabulary")
            .accessibilityIdentifier("openVocabulary")
        }
    }

    @ViewBuilder private var footer: some View {
        if card == .featured {
            VStack(spacing: 2) {
                Menu {
                    Picker("Widget schedule", selection: Binding(get: { plan.frequency }, set: setFrequency)) {
                        ForEach(WordFrequency.allCases, id: \.self) { frequency in
                            Text(frequency.title).tag(frequency)
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "clock")
                        Text("Widget schedule")
                        Text(plan.frequency.title).fontWeight(.semibold)
                        Image(systemName: "chevron.up.chevron.down").font(.caption)
                    }
                    .font(.subheadline)
                    .frame(minHeight: 44)
                }
                .accessibilityLabel("Widget schedule, \(plan.frequency.title)")
                .accessibilityIdentifier("wordFrequency")

                Button {
                    sheet = .guide
                } label: {
                    Label("Add a widget", systemImage: "plus.rectangle.on.rectangle")
                }
                .accessibilityIdentifier("openWidgetGuide")
                .frame(minHeight: 44)
            }
        } else {
            Button {
                select(.featured)
            } label: {
                Label("Back to widget", systemImage: "arrow.left")
            }
            .accessibilityIdentifier("backToWidget")
            .frame(minHeight: 44)
        }
    }

    @ViewBuilder private func lesson(for word: Word) -> some View {
        WordCard(word: word, hidesAnswer: card.hidesAnswer)
        Spacer(minLength: 0)
        if card.hidesAnswer {
            Button("Show answer") {
                card = .detail(word)
            }
            .buttonStyle(ReviewButtonStyle())
            .accessibilityIdentifier("showAnswer")
        } else {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 12))
                : AnyLayout(HStackLayout(spacing: 12))
            layout {
                Button {
                    rate(word, remembered: false)
                } label: {
                    Label("Again", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(ReviewButtonStyle(secondary: true))
                .accessibilityHint("Schedules another review soon.")
                .accessibilityIdentifier("again")

                Button {
                    rate(word, remembered: true)
                } label: {
                    Label("Got it", systemImage: "checkmark")
                }
                .buttonStyle(ReviewButtonStyle())
                .accessibilityHint("Spaces out future reviews.")
                .accessibilityIdentifier("gotIt")
            }
        }
    }

    private func select(_ card: Card) {
        lastRated = nil
        self.card = card
    }

    private func setFrequency(_ frequency: WordFrequency) {
        guard frequency != plan.frequency else { return }
        guard let updated = StudyStore.shared.setFrequency(frequency, at: .now, in: words) else {
            saveFailed = true
            return
        }
        plan = updated
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func rate(_ word: Word, remembered: Bool) {
        let now = Date()
        guard let updated = StudyStore.shared.rate(word, remembered: remembered, at: now) else {
            saveFailed = true
            return
        }

        plan = updated
        if plan.frequency == .hourlyReview { WidgetCenter.shared.reloadAllTimelines() }
        lastRated = word

        // In practice, clear outstanding reviews before introducing a new word.
        let due = words.compactMap { candidate -> (Word, Date)? in
            guard let date = updated.nextReview(for: candidate), date <= now else { return nil }
            return (candidate, date)
        }
        let next = due.min(by: { $0.1 < $1.1 })?.0
            ?? words.first { updated.nextReview(for: $0) == nil }
        card = next.map(Card.prompt) ?? .finished
    }
}

private struct ReviewButtonStyle: ButtonStyle {
    var secondary = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .padding(.vertical, 14)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(secondary ? Color.terracotta : Color.paper)
            .background(secondary ? Color.terracotta.opacity(0.10) : Color.ink,
                        in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
