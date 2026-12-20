import SwiftUI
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
                    if let word {
                        VStack(spacing: 0) {
                            Text("9:41")
                                .font(.system(size: 54, weight: .medium, design: .rounded))
                                .padding(.top, 16)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(word.word)
                                    .font(.headline)
                                Text(word.definition)
                                    .font(.subheadline)
                            }
                            .padding(.horizontal)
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
                    step(3, "Tap the widget area below the clock and choose LingoLock.")
                    step(4, "Pick the rectangular widget for both languages. Close the picker and tap Done.")
                    Divider()
                    Text("How words rotate")
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .accessibilityAddTraits(.isHeader)
                    Text("LingoLock schedules a word each hour and brings it back over the next few days. iOS controls the exact update time.")
                    Text("Choose Again to review a word next hour, or Got it to space out reviews. You can also just read the widget.")
                }
                .foregroundStyle(Color.ink)
                .frame(maxWidth: 540, alignment: .leading)
                .padding(24)
            }
            .background(Color.paper)
            .navigationTitle("Add to Lock Screen")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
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
