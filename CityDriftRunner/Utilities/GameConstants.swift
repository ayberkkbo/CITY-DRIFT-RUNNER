import CoreGraphics
import Foundation

/// Collection of top level constants used throughout the game.
enum GameConstants {
    static let baseSpeed: CGFloat = 200
    static let speedIncreasePerSecond: CGFloat = 4
    static let maxSpeed: CGFloat = 650
    static let laneCount: Int = 3
    static let laneSpacing: CGFloat = 140
    static let playerSize = CGSize(width: 70, height: 140)
    static let obstacleSize = CGSize(width: 70, height: 140)
    static let coinSize = CGSize(width: 50, height: 50)
    static let nitroSize = CGSize(width: 60, height: 60)
    static let nitroDuration: TimeInterval = 2.5
    static let nitroSlowMotionFactor: CGFloat = 0.5
    static let baseSpawnInterval: TimeInterval = 1.5
    static let minSpawnInterval: TimeInterval = 0.55
    static let spawnDecreaseFactor: TimeInterval = 0.02
}
