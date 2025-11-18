import SpriteKit

/// Displays the title screen and navigates to other scenes.
final class MainMenuScene: SKScene {
    private let state = GameState.shared

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        backgroundColor = .black
        configureBackground()
        configureUI()
    }

    private func configureBackground() {
        let gradient = SKSpriteNode(color: .darkGray, size: size)
        gradient.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        gradient.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(gradient)

        let road = SKSpriteNode(color: .gray, size: CGSize(width: size.width * 0.6, height: size.height))
        road.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(road)

        let dashedLine = SKShapeNode(rectOf: CGSize(width: 8, height: size.height))
        dashedLine.fillColor = .yellow
        dashedLine.strokeColor = .yellow
        dashedLine.alpha = 0.4
        road.addChild(dashedLine)
    }

    private func configureUI() {
        let title = SKLabelNode(text: "City Drift Runner")
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 44
        title.position = CGPoint(x: frame.midX, y: frame.maxY - 140)
        addChild(title)

        let bestScore = SKLabelNode(text: "Best: \(state.playerProgress.bestScore)")
        bestScore.fontName = "AvenirNext-DemiBold"
        bestScore.fontSize = 24
        bestScore.position = CGPoint(x: frame.midX, y: frame.maxY - 200)
        addChild(bestScore)

        let coins = SKLabelNode(text: "Coins: \(state.playerProgress.totalCoins)")
        coins.fontSize = 20
        coins.position = CGPoint(x: frame.midX, y: frame.maxY - 240)
        addChild(coins)

        let playButton = UIHelpers.buttonNode(title: "Play") { [weak self] in
            self?.startGame()
        }
        playButton.position = CGPoint(x: frame.midX, y: frame.midY + 80)
        addChild(playButton)

        let garageButton = UIHelpers.buttonNode(title: "Garage") { [weak self] in
            self?.openGarage()
        }
        garageButton.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(garageButton)

        let settingsButton = UIHelpers.buttonNode(title: "Settings") { [weak self] in
            self?.openSettings()
        }
        settingsButton.position = CGPoint(x: frame.midX, y: frame.midY - 80)
        addChild(settingsButton)
    }

    private func startGame() {
        let scene = GameScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene, transition: SKTransition.push(with: .left, duration: 0.5))
    }

    private func openGarage() {
        let scene = GarageScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene, transition: SKTransition.moveIn(with: .left, duration: 0.4))
    }

    private func openSettings() {
        let scene = SettingsScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene, transition: SKTransition.moveIn(with: .down, duration: 0.4))
    }
}
