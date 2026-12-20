import SwiftUI
import WidgetKit
import WordFramework

struct VocabularySheet: View {
    let words: [Word]
    let plan: StudyPlan
    let choose: (Word) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    private var results: [Word] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return words.filter {
            query.isEmpty || $0.word.localizedStandardContains(query)
                || $0.definition.localizedStandardContains(query)
        }.sorted { $0.word.localizedStandardCompare($1.word) == .orderedAscending }
    }

    var body: some View {
        NavigationStack {
            let matches = results
            List(matches) { word in
                Button {
                    choose(word)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(word.word)
                                .font(.system(.title3, design: .serif, weight: .semibold))
                            Text(word.definition)
                                .foregroundStyle(Color.mutedInk)
                            if let due = plan.nextReview(for: word) {
                                Group {
                                    if due <= .now {
                                        Text("Due now")
                                    } else {
                                        Text("Due \(due.formatted(.relative(presentation: .named)))")
                                    }
                                }
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Color.terracotta)
                            }
                        }
                        Spacer()
                        if plan.isLearned(word) {
                            Image(systemName: "checkmark.seal.fill")
                                .accessibilityLabel("Learned")
                        }
                        Image(systemName: "chevron.right")
                            .font(.footnote.bold())
                            .foregroundStyle(Color.mutedInk)
                            .accessibilityHidden(true)
                    }
                    .contentShape(Rectangle())
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("word-\(word.id)")
                .listRowBackground(Color.clear)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .overlay {
                if matches.isEmpty {
                    ContentUnavailableView.search(text: search)
                }
            }
            .foregroundStyle(Color.ink)
            .background(Color.paper)
            .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: "Italian or English")
            .navigationTitle("Vocabulary")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct WidgetGuide: View {
    let word: Word?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    heading("Home Screen")
                    Text("Touch and hold an empty area, then tap Edit and Add Widget (or +). Search for LingoLock, choose a size, and tap Add Widget.")
                    heading("Lock Screen")
                    if let word {
                        VStack(spacing: 0) {
                            Text("9:41")
                                .font(.system(size: 54, weight: .medium, design: .rounded))
                                .padding(.top, 16)
                            WordWidgetFace(word: word, family: .accessoryRectangular, showTranslation: true)
                                .dynamicTypeSize(.large)
                                .frame(width: 160, height: 64)
                                .padding(.vertical, 6)
                            TuscanHills()
                                .frame(height: 86)
                        }
                        .foregroundStyle(.white)
                        .background(Color.pine)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .accessibilityHidden(true)
                    }
                    step(1, "Touch and hold your Lock Screen. Unlock your iPhone if prompted.")
                    step(2, "Tap Customize, then choose the Lock Screen.")
                    step(3, "Tap the widget area under the clock or near the bottom of the screen and choose LingoLock.")
                    step(4, "Choose the rectangle for an Italian example sentence. To hide the English meaning, tap the widget and turn off Show translation. Close the picker and tap Done.")
                    Divider()
                    heading("How words change")
                    Text("Both screens show the same word all day. The next word is scheduled for midnight, though iOS can refresh later. Choose Widget schedule on the main screen for faster changes.")
                    Text("Practice with Again and Got it whenever you like. Only Hourly review mixes due words into the widget.")
                }
                .foregroundStyle(Color.ink)
                .frame(maxWidth: 540, alignment: .leading)
                .padding(24)
            }
            .background(Color.paper)
            .navigationTitle("Add a widget")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func heading(_ title: String) -> some View {
        Text(title)
            .font(.system(.title2, design: .serif, weight: .semibold))
            .accessibilityAddTraits(.isHeader)
    }

    private func step(_ number: Int, _ instruction: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 14) {
            Text("\(number)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(Color.terracotta)
            Text(instruction)
        }
        .accessibilityElement(children: .combine)
    }
}
