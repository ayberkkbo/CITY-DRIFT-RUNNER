import SpriteKit

/// Sprite representing the player's vehicle with helper animation utilities.
final class PlayerCar: SKSpriteNode {
    private(set) var laneIndex: Int = 1
    private var isChangingLane = false
    var nitroCharges: Int = 0
    var isNitroActive = false

    init() {
        super.init(texture: nil, color: .cyan, size: GameConstants.playerSize)
        name = "player"
        configurePhysics()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configurePhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = true
        physicsBody?.categoryBitMask = PhysicsCategory.player
        physicsBody?.collisionBitMask = PhysicsCategory.boundary
        physicsBody?.contactTestBitMask = PhysicsCategory.obstacle | PhysicsCategory.coin | PhysicsCategory.nitro
        physicsBody?.affectedByGravity = false
    }

    func move(toLane lane: Int, lanePositions: [CGFloat], duration: TimeInterval) {
        guard lane >= 0, lane < lanePositions.count, !isChangingLane else { return }
        isChangingLane = true
        laneIndex = lane
        let targetX = lanePositions[lane]
        let action = SKAction.moveTo(x: targetX, duration: duration)
        action.timingMode = .easeInEaseOut
        run(action) { [weak self] in
            self?.isChangingLane = false
        }
    }
}
