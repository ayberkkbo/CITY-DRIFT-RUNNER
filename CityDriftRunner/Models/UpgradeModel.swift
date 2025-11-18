import CoreGraphics
import Foundation

enum ControlMode: String, Codable {
    case touch
    case tilt
}

struct CarStats: Codable {
    let id: String
    let displayName: String
    let baseSpeed: CGFloat
    let handling: CGFloat
    let nitroEfficiency: CGFloat
    var engineLevel: Int
    var tiresLevel: Int
    var nitroLevel: Int
    let basePrice: Int

    func topSpeed() -> CGFloat {
        baseSpeed + CGFloat(engineLevel) * 15
    }

    func laneChangeDuration() -> TimeInterval {
        TimeInterval(max(0.25, 0.45 - CGFloat(tiresLevel) * 0.03))
    }

    func nitroDuration() -> TimeInterval {
        GameConstants.nitroDuration + TimeInterval(nitroLevel) * 0.3
    }
}

struct PlayerProgress: Codable {
    var bestScore: Int
    var totalCoins: Int
    var unlockedCarIDs: Set<String>
    var selectedCarID: String
}

struct SettingsModel: Codable {
    var soundEnabled: Bool
    var hapticsEnabled: Bool
    var controlMode: ControlMode
}
