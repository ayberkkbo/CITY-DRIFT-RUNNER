import SpriteKit

/// Helper factory functions for common UI elements.
enum UIHelpers {
    static func buttonNode(title: String, action: @escaping () -> Void) -> SKNode {
        let node = ButtonNode(title: title, action: action)
        return node
    }
}

final class ButtonNode: SKNode {
    private let background: SKShapeNode
    private let label: SKLabelNode
    private let action: () -> Void

    init(title: String, action: @escaping () -> Void) {
        self.action = action
        background = SKShapeNode(rectOf: CGSize(width: 240, height: 60), cornerRadius: 12)
        background.fillColor = .systemBlue
        background.strokeColor = .white
        background.lineWidth = 2

        label = SKLabelNode(text: title)
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 26
        label.verticalAlignmentMode = .center

        super.init()
        isUserInteractionEnabled = true
        addChild(background)
        addChild(label)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        background.alpha = 0.7
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        background.alpha = 1.0
        action()
    }
}
