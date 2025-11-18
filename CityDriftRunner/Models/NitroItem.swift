import SpriteKit

final class NitroItem: SKSpriteNode {
    init() {
        super.init(texture: nil, color: .systemTeal, size: GameConstants.nitroSize)
        name = "nitro"
        configurePhysics()
        run(spinAnimation())
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configurePhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = false
        physicsBody?.categoryBitMask = PhysicsCategory.nitro
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.contactTestBitMask = PhysicsCategory.player
    }

    private func spinAnimation() -> SKAction {
        let rotate = SKAction.rotate(byAngle: .pi, duration: 0.6)
        return SKAction.repeatForever(rotate)
    }
}
