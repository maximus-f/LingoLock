import AVFoundation
import SwiftUI
import WordFramework

extension Color {
    static let paper = adaptive(0xFAF7EE, 0x101D1A)
    static let ink = adaptive(0x153E34, 0xFCF7E8)
    static let mutedInk = adaptive(0x52645D, 0xB6C8BF)
    static let terracotta = adaptive(0xA23F21, 0xFFAA83)
    static let pine = Color(red: 0.06, green: 0.25, blue: 0.22)

    private static func adaptive(_ day: Int, _ night: Int) -> Color {
        Color(uiColor: UIColor { traits in
            let rgb = traits.userInterfaceStyle == .dark ? night : day
            return UIColor(red: CGFloat(rgb >> 16) / 255,
                           green: CGFloat((rgb >> 8) & 255) / 255,
                           blue: CGFloat(rgb & 255) / 255, alpha: 1)
        })
    }
}

struct WordCard: View {
    let word: Word
    let hidesAnswer: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 49
    @State private var speaker: AVSpeechSynthesizer?
    @State private var missingVoice = false

    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        ItalianFlag()
                        Text("ITALIAN")
                            .font(.caption.bold())
                            .tracking(1.7)
                        Spacer()
                        Button(action: pronounce) {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.headline)
                                .frame(width: 46, height: 46)
                                .background(.white.opacity(0.13), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Hear Italian pronunciation")
                        .accessibilityIdentifier("pronounce")
                    }
                    Text(word.word)
                        .font(.system(size: titleSize, weight: .semibold, design: .serif))
                        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                        .minimumScaleFactor(0.48)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("wordTitle")
                    if hidesAnswer {
                        Text("What does it mean?")
                            .font(.title3.italic())
                    } else {
                        Text(word.definition)
                            .font(.title3)
                            .accessibilityIdentifier("definition")
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 18)
                .padding(.bottom, 6)

                TuscanHills()
                    .frame(height: 86)
            }
            .foregroundStyle(Color(red: 1, green: 0.98, blue: 0.9))
            .background(Color.pine)
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))

            VStack(alignment: .leading, spacing: 8) {
                Text("IN CONTEXT")
                    .font(.caption.bold())
                    .tracking(1.4)
                    .foregroundStyle(Color.terracotta)
                Text(word.example)
                    .font(.system(.title3, design: .serif, weight: .medium))
                    .lineSpacing(3)
                if !hidesAnswer {
                    Text(word.translation)
                        .foregroundStyle(Color.mutedInk)
                        .accessibilityIdentifier("translation")
                }
            }
            .padding(.horizontal, 8)
        }
        .onDisappear { speaker?.stopSpeaking(at: .immediate) }
        .onChange(of: word) { _, _ in speaker?.stopSpeaking(at: .immediate) }
        .alert("Italian voice unavailable", isPresented: $missingVoice) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Install an Italian voice in Accessibility settings to hear pronunciations.")
        }
    }

    private func pronounce() {
        guard let voice = AVSpeechSynthesisVoice(language: "it-IT") else {
            missingVoice = true
            return
        }
        let speech = speaker ?? AVSpeechSynthesizer()
        speaker = speech
        speech.stopSpeaking(at: .immediate)
        let phrase = AVSpeechUtterance(string: word.word)
        phrase.voice = voice
        phrase.rate = AVSpeechUtteranceDefaultSpeechRate * 0.88
        speech.speak(phrase)
    }
}

private struct ItalianFlag: View {
    var body: some View {
        HStack(spacing: 0) {
            Color(red: 0.15, green: 0.67, blue: 0.4)
            Color.white
            Color(red: 0.92, green: 0.34, blue: 0.24)
        }
        .frame(width: 21, height: 14)
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .accessibilityHidden(true)
    }
}

/// A small, scalable landscape along the bottom of the card.
struct TuscanHills: View {
    var body: some View {
        Canvas { context, size in
            let width = size.width
            let height = size.height
            let sun = CGRect(x: width * 0.76 - 30, y: 4, width: 60, height: 60)
            context.fill(Path(ellipseIn: sun), with: .color(Color(red: 1, green: 0.54, blue: 0.32)))

            func hill(start: CGFloat, crest: CGPoint, end: CGFloat) -> Path {
                Path { path in
                    path.move(to: CGPoint(x: 0, y: start))
                    path.addQuadCurve(to: CGPoint(x: width, y: end), control: crest)
                    path.addLine(to: CGPoint(x: width, y: height))
                    path.addLine(to: CGPoint(x: 0, y: height))
                    path.closeSubpath()
                }
            }

            let ridge = hill(start: 65, crest: CGPoint(x: width * 0.65, y: 13), end: 32)
            context.fill(ridge, with: .color(Color(red: 0.64, green: 0.72, blue: 0.51)))
            let orchard = hill(start: 28, crest: CGPoint(x: width * 0.35, y: 28), end: 86)
            context.fill(orchard, with: .color(Color(red: 0.31, green: 0.53, blue: 0.39)))

            let shade = Color(red: 0.05, green: 0.21, blue: 0.18)
            for (offset, top) in [(0, 21), (17, 1), (34, 13)] {
                let x = width * 0.21 + CGFloat(offset)
                let crown = CGRect(x: x - 6, y: CGFloat(top), width: 12, height: CGFloat(50 - top))
                context.fill(Path(ellipseIn: crown), with: .color(shade))
                context.fill(Path(CGRect(x: x - 1, y: 40, width: 2, height: 20)), with: .color(shade))
            }

            let field = hill(start: 76, crest: CGPoint(x: width * 0.56, y: 38), end: 47)
            context.fill(field, with: .color(Color(red: 0.18, green: 0.4, blue: 0.31)))
            let foreground = hill(start: 51, crest: CGPoint(x: width * 0.47, y: 50), end: 102)
            context.fill(foreground, with: .color(shade))
        }
        .accessibilityHidden(true)
    }
}
