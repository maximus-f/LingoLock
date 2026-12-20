import AppIntents
import WidgetKit

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Italian word"
    static var description = IntentDescription("Show the English meaning on rectangular Lock Screen and Home Screen widgets.")

    @Parameter(title: "Show translation", default: true)
    var showTranslation: Bool
}
