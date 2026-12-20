import AppIntents
import WidgetKit

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Italian word"
    static var description = IntentDescription("Choose whether to show the English meaning on your widget.")

    @Parameter(title: "Show translation", default: true)
    var showTranslation: Bool
}
