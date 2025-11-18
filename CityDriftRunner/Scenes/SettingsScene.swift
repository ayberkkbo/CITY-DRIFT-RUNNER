import SpriteKit

/// Presents toggles for audio, haptics and control preferences.
final class SettingsScene: SKScene {
    private let state = GameState.shared
    private let soundLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
    private let hapticsLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
    private let controlLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        backgroundColor = .black
        configureUI()
        refreshLabels()
    }

    private func configureUI() {
        let title = SKLabelNode(text: "Settings")
        title.fontSize = 40
        title.position = CGPoint(x: frame.midX, y: frame.maxY - 120)
        addChild(title)

        soundLabel.position = CGPoint(x: frame.midX, y: frame.midY + 40)
        addChild(soundLabel)
        let soundButton = UIHelpers.buttonNode(title: "Toggle Sound") { [weak self] in self?.toggleSound() }
        soundButton.position = CGPoint(x: frame.midX, y: frame.midY)
        addChild(soundButton)

        hapticsLabel.position = CGPoint(x: frame.midX, y: frame.midY - 60)
        addChild(hapticsLabel)
        let hapticsButton = UIHelpers.buttonNode(title: "Toggle Haptics") { [weak self] in self?.toggleHaptics() }
        hapticsButton.position = CGPoint(x: frame.midX, y: frame.midY - 100)
        addChild(hapticsButton)

        controlLabel.position = CGPoint(x: frame.midX, y: frame.midY - 160)
        addChild(controlLabel)
        let controlButton = UIHelpers.buttonNode(title: "Switch Control") { [weak self] in self?.toggleControl() }
        controlButton.position = CGPoint(x: frame.midX, y: frame.midY - 200)
        addChild(controlButton)

        let backButton = UIHelpers.buttonNode(title: "Back") { [weak self] in self?.goBack() }
        backButton.position = CGPoint(x: frame.midX, y: frame.minY + 80)
        addChild(backButton)
    }

    private func refreshLabels() {
        soundLabel.text = "Sound: \(state.settings.soundEnabled ? "On" : "Off")"
        hapticsLabel.text = "Haptics: \(state.settings.hapticsEnabled ? "On" : "Off")"
        controlLabel.text = "Control: \(state.settings.controlMode == .touch ? "Touch" : "Tilt")"
    }

    private func toggleSound() {
        state.settings.soundEnabled.toggle()
        state.save()
        refreshLabels()
    }

    private func toggleHaptics() {
        state.settings.hapticsEnabled.toggle()
        state.save()
        refreshLabels()
    }

    private func toggleControl() {
        state.settings.controlMode = state.settings.controlMode == .touch ? .tilt : .touch
        state.save()
        refreshLabels()
    }

    private func goBack() {
        let scene = MainMenuScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene, transition: SKTransition.moveIn(with: .right, duration: 0.4))
    }
}
