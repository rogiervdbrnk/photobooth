import Foundation

/// Snelle kerstteksten voor de strip, gelokaliseerd via de string catalog.
struct ChristmasTextPreset: Identifiable {
    let id: String
    let text: String

    static let all: [ChristmasTextPreset] = [
        ChristmasTextPreset(
            id: "merry_christmas",
            text: String(localized: "christmas.text_preset.merry_christmas")
        ),
        ChristmasTextPreset(
            id: "santa",
            text: String(localized: "christmas.text_preset.santa")
        ),
        ChristmasTextPreset(
            id: "holidays",
            text: String(localized: "christmas.text_preset.holidays")
        )
    ]
}
