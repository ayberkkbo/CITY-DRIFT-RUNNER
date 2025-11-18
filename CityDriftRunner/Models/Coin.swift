import SpriteKit

final class Coin: SKSpriteNode {
    init() {
        super.init(texture: nil, color: .yellow, size: GameConstants.coinSize)
        name = "coin"
        configurePhysics()
        run(pulsingAnimation())
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func configurePhysics() {
        physicsBody = SKPhysicsBody(circleOfRadius: size.width / 2)
        physicsBody?.isDynamic = false
        physicsBody?.categoryBitMask = PhysicsCategory.coin
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.contactTestBitMask = PhysicsCategory.player
    }

    private func pulsingAnimation() -> SKAction {
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.4)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.4)
        scaleUp.timingMode = .easeInEaseOut
        scaleDown.timingMode = .easeInEaseOut
        return SKAction.repeatForever(SKAction.sequence([scaleUp, scaleDown]))
    }
}
