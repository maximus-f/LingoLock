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
            VStack(alignment: .leading, spacing: 1) {
                Text(word.word)
                    .font(.headline)
                    .lineLimit(showTranslation ? 1 : 2)
                if showTranslation {
                    Text(word.definition)
                        .font(.subheadline)
                        .lineLimit(1)
                }
            }
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .leading)
        case .accessoryInline:
            // The date shares this single line with the widget.
            Text(word.word)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        case .accessoryCircular:
            Text(word.word)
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
