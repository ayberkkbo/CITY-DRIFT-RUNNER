import SpriteKit

/// Allows players to inspect, purchase and upgrade cars.
final class GarageScene: SKScene {
    private let state = GameState.shared
    private var carIndex = 0
    private let carSprite = SKSpriteNode(color: .cyan, size: CGSize(width: 160, height: 320))
    private let nameLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let statsLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
    private let coinsLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
    private var actionButton: SKNode?

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        backgroundColor = .black
        carIndex = state.availableCars.firstIndex(where: { $0.id == state.playerProgress.selectedCarID }) ?? 0
        configureLayout()
        refreshUI()
    }

    private func configureLayout() {
        let title = SKLabelNode(text: "Garage")
        title.fontSize = 40
        title.position = CGPoint(x: frame.midX, y: frame.maxY - 120)
        addChild(title)

        carSprite.position = CGPoint(x: frame.midX, y: frame.midY + 80)
        addChild(carSprite)

        nameLabel.fontSize = 28
        nameLabel.position = CGPoint(x: frame.midX, y: frame.midY - 40)
        addChild(nameLabel)

        statsLabel.fontSize = 20
        statsLabel.position = CGPoint(x: frame.midX, y: frame.midY - 90)
        statsLabel.horizontalAlignmentMode = .center
        statsLabel.verticalAlignmentMode = .center
        addChild(statsLabel)

        coinsLabel.fontSize = 20
        coinsLabel.position = CGPoint(x: frame.midX, y: frame.minY + 80)
        addChild(coinsLabel)

        let leftArrow = UIHelpers.buttonNode(title: "<") { [weak self] in self?.changeCar(direction: -1) }
        leftArrow.position = CGPoint(x: frame.midX - 200, y: frame.midY + 40)
        addChild(leftArrow)

        let rightArrow = UIHelpers.buttonNode(title: ">") { [weak self] in self?.changeCar(direction: 1) }
        rightArrow.position = CGPoint(x: frame.midX + 200, y: frame.midY + 40)
        addChild(rightArrow)

        let backButton = UIHelpers.buttonNode(title: "Back") { [weak self] in self?.goBack() }
        backButton.position = CGPoint(x: frame.minX + 120, y: frame.minY + 60)
        addChild(backButton)

        let engineButton = UIHelpers.buttonNode(title: "Engine +") { [weak self] in self?.upgrade(.engine) }
        engineButton.position = CGPoint(x: frame.midX - 150, y: frame.midY - 180)
        addChild(engineButton)

        let tiresButton = UIHelpers.buttonNode(title: "Tires +") { [weak self] in self?.upgrade(.tires) }
        tiresButton.position = CGPoint(x: frame.midX, y: frame.midY - 180)
        addChild(tiresButton)

        let nitroButton = UIHelpers.buttonNode(title: "Nitro +") { [weak self] in self?.upgrade(.nitro) }
        nitroButton.position = CGPoint(x: frame.midX + 150, y: frame.midY - 180)
        addChild(nitroButton)
    }

    private func refreshUI() {
        let car = state.availableCars[carIndex]
        nameLabel.text = car.displayName
        statsLabel.text = "Speed: \(Int(car.topSpeed()))\nHandling: \(String(format: "%.1f", car.handling))\nNitro: \(String(format: "%.1f", car.nitroEfficiency))"
        coinsLabel.text = "Coins: \(state.playerProgress.totalCoins)"
        carSprite.color = color(for: car)

        actionButton?.removeFromParent()
        let buttonTitle: String
        let buttonAction: () -> Void
        if state.playerProgress.unlockedCarIDs.contains(car.id) {
            buttonTitle = car.id == state.playerProgress.selectedCarID ? "Selected" : "Select"
            buttonAction = { [weak self] in self?.selectCurrentCar() }
        } else {
            buttonTitle = "Buy (\(car.basePrice))"
            buttonAction = { [weak self] in self?.buyCurrentCar() }
        }
        let button = UIHelpers.buttonNode(title: buttonTitle, action: buttonAction)
        button.position = CGPoint(x: frame.midX, y: frame.minY + 150)
        addChild(button)
        actionButton = button
    }

    private func color(for car: CarStats) -> UIColor {
        switch car.id {
        case "sport":
            return .systemRed
        case "suv":
            return .systemGreen
        default:
            return .cyan
        }
    }

    private func changeCar(direction: Int) {
        carIndex = (carIndex + direction + state.availableCars.count) % state.availableCars.count
        refreshUI()
    }

    private func selectCurrentCar() {
        let car = state.availableCars[carIndex]
        state.selectCar(car.id)
        refreshUI()
    }

    private func buyCurrentCar() {
        let car = state.availableCars[carIndex]
        if state.unlockCar(car.id, price: car.basePrice) {
            refreshUI()
        }
    }

    private func upgrade(_ type: UpgradeType) {
        let car = state.availableCars[carIndex]
        if state.playerProgress.unlockedCarIDs.contains(car.id) {
            _ = state.upgradeCar(id: car.id, type: type)
            refreshUI()
        }
    }

    private func goBack() {
        let scene = MainMenuScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene, transition: SKTransition.moveIn(with: .right, duration: 0.4))
    }
}
