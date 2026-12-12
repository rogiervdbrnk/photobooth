import Foundation

/// Beschrijft welke decoratieve frame- of feeststijl rond de foto's gebruikt wordt.
enum PhotoFrameStyle: String, CaseIterable, Identifiable, Codable {
    case none
    case snowflakes
    case santa
    case christmasTree
    case balloons
    case confetti
    case stars
    case disco

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .none:
            return String(localized: "photo_frame.none")
        case .balloons:
            return String(localized: "photo_frame.balloons")
        case .confetti:
            return String(localized: "photo_frame.confetti")
        case .stars:
            return String(localized: "photo_frame.stars")
        case .disco:
            return String(localized: "photo_frame.disco")
        case .snowflakes:
            return String(localized: "photo_frame.snowflakes")
        case .santa:
            return String(localized: "photo_frame.santa")
        case .christmasTree:
            return String(localized: "photo_frame.christmasTree")
        }
    }

    var isChristmas: Bool {
        switch self {
        case .snowflakes, .santa, .christmasTree:
            return true
        default:
            return false
        }
    }
}