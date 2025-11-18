import SpriteKit

/// Represents AI traffic vehicles that the player must avoid.
final class ObstacleCar: SKSpriteNode {
    var laneIndex: Int = 0
    var speed: CGFloat = GameConstants.baseSpeed

    init(color: UIColor) {
        super.init(texture: nil, color: color, size: GameConstants.obstacleSize)
        name = "obstacle"
        configurePhysics()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configurePhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = true
        physicsBody?.categoryBitMask = PhysicsCategory.obstacle
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.contactTestBitMask = PhysicsCategory.player
        physicsBody?.affectedByGravity = false
    }
}
