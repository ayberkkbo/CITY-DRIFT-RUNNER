import UIKit
import SpriteKit

/// Hosts the SpriteKit view and transitions to the main menu scene.
class GameViewController: UIViewController {
    private let skView = SKView(frame: UIScreen.main.bounds)

    override func viewDidLoad() {
        super.viewDidLoad()
        skView.ignoresSiblingOrder = true
        skView.showsFPS = true
        skView.showsNodeCount = true
        view = skView
        presentMainMenu()
    }

    private func presentMainMenu() {
        let scene = MainMenuScene(size: skView.bounds.size)
        scene.scaleMode = .aspectFill
        skView.presentScene(scene)
    }
}
