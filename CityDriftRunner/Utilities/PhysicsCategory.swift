import Foundation

struct PhysicsCategory {
    static let none: UInt32 = 0
    static let player: UInt32 = 1 << 0
    static let obstacle: UInt32 = 1 << 1
    static let coin: UInt32 = 1 << 2
    static let nitro: UInt32 = 1 << 3
    static let boundary: UInt32 = 1 << 4
}
