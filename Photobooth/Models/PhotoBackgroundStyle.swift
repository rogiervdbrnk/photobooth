import Foundation

/// Beschrijft een feestelijke achtergrond die achter de persoon op de foto geplaatst wordt
/// met behulp van persoon-segmentatie.
enum PhotoBackgroundStyle: String, CaseIterable, Identifiable, Codable {
    case none
    case winterWonderland
    case santaScene
    case christmasTree
    case confetti
    case gold
    case hearts
    case stars
    case rainbow

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .none:
            return String(localized: "photo_background.none")
        case .confetti:
            return String(localized: "photo_background.confetti")
        case .gold:
            return String(localized: "photo_background.gold")
        case .hearts:
            return String(localized: "photo_background.hearts")
        case .stars:
            return String(localized: "photo_background.stars")
        case .rainbow:
            return String(localized: "photo_background.rainbow")
        case .winterWonderland:
            return String(localized: "photo_background.winterWonderland")
        case .santaScene:
            return String(localized: "photo_background.santaScene")
        case .christmasTree:
            return String(localized: "photo_background.christmasTree")
        }
    }

    var isChristmas: Bool {
        switch self {
        case .winterWonderland, .santaScene, .christmasTree:
            return true
        default:
            return false
        }
    }
}
