import SwiftUI
import WidgetKit
import WordFramework

/// Shared with the app's setup guide so its example uses the actual widget layout.
struct WordWidgetFace: View {
    let word: Word
    let family: WidgetFamily
    let showTranslation: Bool

    var body: some View {
        switch family {
        case .accessoryRectangular:
            ViewThatFits(in: .vertical) {
                LockScreenLesson(word: word, showTranslation: showTranslation)
                LockScreenLesson(word: word, showTranslation: showTranslation, compact: true)
                // Keep the essentials readable at large accessibility sizes.
                VStack(alignment: .leading, spacing: 1) {
                    Text(word.word)
                        .font(.system(.headline, design: .serif, weight: .bold))
                        .lineLimit(showTranslation ? 1 : 2)
                    if showTranslation {
                        Text(word.definition).font(.subheadline).lineLimit(1)
                    }
                }
                .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        case .accessoryInline:
            // The date shares this single line with the widget.
            Text(word.word)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Text(word.word)
                    .font(.system(.subheadline, design: .serif, weight: .bold))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 3)
            }
        default:
            VStack(alignment: .leading, spacing: 4) {
                Label("Italian", systemImage: "lock.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 4)
                Text(word.word)
                    .font(.system(family == .systemSmall ? .title2 : .largeTitle,
                                  design: .serif, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                if showTranslation {
                    Text(word.definition)
                        .font(.subheadline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer(minLength: 0)
                if family == .systemMedium {
                    Text(word.example)
                        .font(.footnote.italic())
                        .lineLimit(2)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Share the first line so the Italian example can use the remaining height.
struct LockScreenLesson: View {
    let word: Word
    let showTranslation: Bool
    var compact = false

    private var heading: Text {
        let italian = Text(word.word)
            .font(.system(compact ? .headline : .title3, design: .serif, weight: .bold))
        guard showTranslation else { return italian }
        let english = Text(word.definition)
            .font(compact ? .footnote.weight(.medium) : .subheadline.weight(.medium))
        return Text("\(italian) · \(english)")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 1 : 2) {
            heading
                .lineLimit(1)
                .allowsTightening(true)
                .minimumScaleFactor(0.65)
            Text(word.example)
                .font((compact ? Font.caption : .footnote).weight(.medium).italic())
                .lineLimit(nil)
                // Let ViewThatFits see the entire sentence before picking a size.
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
