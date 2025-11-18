import SpriteKit
import CoreMotion

/// Core endless runner gameplay scene.
final class GameScene: SKScene, SKPhysicsContactDelegate {
    private let state = GameState.shared
    private let player = PlayerCar()
    private let motionManager = CMMotionManager()

    private var lanePositions: [CGFloat] = []
    private var lastUpdateTime: TimeInterval?
    private var spawnTimer: TimeInterval = 0
    private var elapsedTime: TimeInterval = 0
    private var currentSpeed: CGFloat = GameConstants.baseSpeed
    private var nitroTimer: TimeInterval = 0

    private var distanceLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private var scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private var coinLabel = SKLabelNode(fontNamed: "AvenirNext-Regular")
    private var nitroButton: SKShapeNode = SKShapeNode(rectOf: CGSize(width: 140, height: 60), cornerRadius: 20)
    private var pauseButton: SKLabelNode = SKLabelNode(text: "II")

    private var roadSegments: [SKSpriteNode] = []
    private var isGamePaused = false
    private var isGameOver = false
    private var pauseOverlay: PauseOverlay?

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        physicsWorld.contactDelegate = self
        state.resetRunState()
        backgroundColor = .black
        setupRoad()
        setupLanes()
        setupPlayer()
        setupHUD()
        configureControls()
    }

    private func setupRoad() {
        for i in 0..<2 {
            let road = SKSpriteNode(color: .darkGray, size: CGSize(width: size.width * 0.7, height: size.height))
            road.position = CGPoint(x: frame.midX, y: CGFloat(i) * size.height)
            addChild(road)
            roadSegments.append(road)
        }
    }

    private func setupLanes() {
        let startX = frame.midX - CGFloat(GameConstants.laneCount - 1) * GameConstants.laneSpacing / 2
        lanePositions = (0..<GameConstants.laneCount).map { index in
            startX + CGFloat(index) * GameConstants.laneSpacing
        }
    }

    private func setupPlayer() {
        player.position = CGPoint(x: lanePositions[1], y: frame.minY + 200)
        addChild(player)
    }

    private func setupHUD() {
        distanceLabel.fontSize = 24
        distanceLabel.position = CGPoint(x: frame.minX + 120, y: frame.maxY - 60)
        distanceLabel.horizontalAlignmentMode = .left
        addChild(distanceLabel)

        scoreLabel.fontSize = 24
        scoreLabel.position = CGPoint(x: frame.maxX - 120, y: frame.maxY - 60)
        scoreLabel.horizontalAlignmentMode = .right
        addChild(scoreLabel)

        coinLabel.fontSize = 20
        coinLabel.position = CGPoint(x: frame.minX + 120, y: frame.maxY - 90)
        coinLabel.horizontalAlignmentMode = .left
        addChild(coinLabel)

        nitroButton.fillColor = .systemBlue
        nitroButton.position = CGPoint(x: frame.midX, y: frame.minY + 80)
        let label = SKLabelNode(text: "Nitro")
        label.fontName = "AvenirNext-Bold"
        label.fontSize = 22
        label.verticalAlignmentMode = .center
        label.name = "nitroLabel"
        nitroButton.addChild(label)
        nitroButton.name = "nitroButton"
        addChild(nitroButton)

        pauseButton.fontName = "AvenirNext-Bold"
        pauseButton.fontSize = 28
        pauseButton.position = CGPoint(x: frame.maxX - 50, y: frame.maxY - 60)
        pauseButton.name = "pauseButton"
        addChild(pauseButton)

        updateHUD()
    }

    private func configureControls() {
        if state.settings.controlMode == .tilt && motionManager.isDeviceMotionAvailable {
            motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
            motionManager.startDeviceMotionUpdates()
        } else {
            motionManager.stopDeviceMotionUpdates()
        }
    }

    private func updateHUD() {
        distanceLabel.text = String(format: "%.0f m", state.currentDistance)
        scoreLabel.text = "Score: \(state.currentScore) | Best: \(state.playerProgress.bestScore)"
        coinLabel.text = "Coins: \(state.playerProgress.totalCoins + state.currentCoinsEarned)"
        if let nitroLabel = nitroButton.childNode(withName: "nitroLabel") as? SKLabelNode {
            nitroLabel.text = "Nitro (\(player.nitroCharges))"
        }
    }

    override func update(_ currentTime: TimeInterval) {
        guard let lastUpdateTime else {
            self.lastUpdateTime = currentTime
            return
        }
        let delta = currentTime - lastUpdateTime
        self.lastUpdateTime = currentTime
        guard !isGameOver, !isGamePaused else { return }
        elapsedTime += delta
        spawnTimer += delta

        updateSpeed(delta: delta)
        moveRoad(delta: delta)
        moveObstacles(delta: delta)
        applyTiltControl()
        spawnObjectsIfNeeded()
        updateHUD()

        if player.isNitroActive {
            nitroTimer -= delta
            if nitroTimer <= 0 {
                deactivateNitro()
            }
        }
    }

    private func updateSpeed(delta: TimeInterval) {
        let selectedCar = state.carForSelectedID()
        let targetSpeed = min(GameConstants.baseSpeed + CGFloat(elapsedTime) * GameConstants.speedIncreasePerSecond,
                              selectedCar.topSpeed())
        currentSpeed = targetSpeed
        state.currentDistance += currentSpeed * CGFloat(delta) * 0.05
        state.currentScore = Int(state.currentDistance) + state.currentCoinsEarned * 10
    }

    private func moveRoad(delta: TimeInterval) {
        let offset = currentSpeed * CGFloat(delta)
        for road in roadSegments {
            road.position.y -= offset
            if road.position.y < frame.minY - size.height / 2 {
                road.position.y += size.height * 2
            }
        }
    }

    private func moveObstacles(delta: TimeInterval) {
        let speedMultiplier: CGFloat = player.isNitroActive ? 1.4 : 1.0
        let downward = currentSpeed * CGFloat(delta) * speedMultiplier
        enumerateChildNodes(withName: "obstacle") { node, _ in
            node.position.y -= downward
            if node.position.y < self.frame.minY - 200 {
                node.removeFromParent()
            }
        }
        enumerateChildNodes(withName: "coin") { node, _ in
            node.position.y -= downward
            if node.position.y < self.frame.minY - 200 {
                node.removeFromParent()
            }
        }
        enumerateChildNodes(withName: "nitro") { node, _ in
            node.position.y -= downward
            if node.position.y < self.frame.minY - 200 {
                node.removeFromParent()
            }
        }
    }

    private func applyTiltControl() {
        guard state.settings.controlMode == .tilt,
              let data = motionManager.deviceMotion else { return }
        let roll = data.attitude.roll
        if roll > 0.08 {
            changeLane(direction: 1)
        } else if roll < -0.08 {
            changeLane(direction: -1)
        }
    }

    private func spawnObjectsIfNeeded() {
        let interval = max(GameConstants.minSpawnInterval,
                           GameConstants.baseSpawnInterval - elapsedTime * GameConstants.spawnDecreaseFactor)
        if spawnTimer >= interval {
            spawnTimer = 0
            spawnObstacle()
            if Int.random(in: 0..<3) == 0 { spawnCoin() }
            if Int.random(in: 0..<8) == 0 { spawnNitro() }
        }
    }

    private func spawnObstacle() {
        let lane = availableLane()
        let obstacle = ObstacleCar(color: .red)
        obstacle.position = CGPoint(x: lanePositions[lane], y: frame.maxY + obstacle.size.height)
        obstacle.laneIndex = lane
        addChild(obstacle)
    }

    private func spawnCoin() {
        let lane = Int.random(in: 0..<lanePositions.count)
        let coin = Coin()
        coin.position = CGPoint(x: lanePositions[lane], y: frame.maxY + 200)
        addChild(coin)
    }

    private func spawnNitro() {
        let lane = Int.random(in: 0..<lanePositions.count)
        let nitro = NitroItem()
        nitro.position = CGPoint(x: lanePositions[lane], y: frame.maxY + 250)
        addChild(nitro)
    }

    private func availableLane() -> Int {
        var freeLanes = Array(0..<lanePositions.count)
        enumerateChildNodes(withName: "obstacle") { node, stop in
            if abs(node.position.y - self.frame.maxY) < 400, let obstacle = node as? ObstacleCar {
                freeLanes.removeAll(where: { $0 == obstacle.laneIndex })
            }
        }
        if freeLanes.isEmpty {
            return Int.random(in: 0..<lanePositions.count)
        } else {
            return freeLanes.randomElement() ?? 1
        }
    }

    private func changeLane(direction: Int) {
        let newLane = player.laneIndex + direction
        let car = state.carForSelectedID()
        player.move(toLane: min(max(newLane, 0), lanePositions.count - 1),
                    lanePositions: lanePositions,
                    duration: car.laneChangeDuration())
    }

    private func activateNitro() {
        guard player.nitroCharges > 0, !player.isNitroActive else { return }
        player.nitroCharges -= 1
        player.isNitroActive = true
        nitroTimer = state.carForSelectedID().nitroDuration()
        scene?.speed = 1.2
        run(SKAction.playSoundFileNamed("nitro.wav", waitForCompletion: false))
    }

    private func deactivateNitro() {
        player.isNitroActive = false
        scene?.speed = 1.0
    }

    private func handleGameOver() {
        guard !isGameOver else { return }
        motionManager.stopDeviceMotionUpdates()
        state.updateBestScore(state.currentScore)
        state.addCoins(state.currentCoinsEarned)
        let overlay = GameOverOverlay(size: size,
                                      score: state.currentScore,
                                      best: state.playerProgress.bestScore,
                                      coins: state.currentCoinsEarned) { [weak self] action in
            switch action {
            case .retry:
                self?.restart()
            case .garage:
                self?.goToGarage()
            case .menu:
                self?.goToMenu()
            }
        }
        overlay.zPosition = 999
        addChild(overlay)
        isGameOver = true
        isGamePaused = true
    }

    private func restart() {
        let scene = GameScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene, transition: SKTransition.fade(withDuration: 0.4))
    }

    private func goToGarage() {
        let scene = GarageScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene)
    }

    private func goToMenu() {
        let scene = MainMenuScene(size: size)
        scene.scaleMode = scaleMode
        view?.presentScene(scene)
    }

    // MARK: - Input Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = nodes(at: location)
        if nodes.contains(where: { $0.name == "nitroButton" }) && !isGamePaused && !isGameOver {
            activateNitro()
            return
        }
        if nodes.contains(where: { $0.name == "pauseButton" }) && !isGamePaused && !isGameOver {
            togglePause()
            return
        }
        guard !isGamePaused, !isGameOver else { return }
        handleTouch(location: location)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard state.settings.controlMode == .touch,
              let touch = touches.first,
              !isGamePaused,
              !isGameOver else { return }
        handleTouch(location: touch.location(in: self))
    }

    private func handleTouch(location: CGPoint) {
        guard state.settings.controlMode == .touch else { return }
        let direction = location.x > frame.midX ? 1 : -1
        changeLane(direction: direction)
    }

    private func togglePause() {
        if isGamePaused {
            resumeGame()
        } else {
            pauseGame()
        }
    }

    private func pauseGame() {
        guard !isGameOver, pauseOverlay == nil else { return }
        isGamePaused = true
        let overlay = PauseOverlay(size: size) { [weak self] action in
            switch action {
            case .resume:
                self?.resumeGame()
            case .garage:
                self?.goToGarage()
            case .menu:
                self?.goToMenu()
            }
        }
        overlay.zPosition = 900
        addChild(overlay)
        pauseOverlay = overlay
    }

    private func resumeGame() {
        pauseOverlay?.removeFromParent()
        pauseOverlay = nil
        if !isGameOver {
            isGamePaused = false
        }
    }

    // MARK: - Physics

    func didBegin(_ contact: SKPhysicsContact) {
        let categories = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        switch categories {
        case PhysicsCategory.player | PhysicsCategory.obstacle:
            handleGameOver()
        case PhysicsCategory.player | PhysicsCategory.coin:
            if let coin = (contact.bodyA.node as? Coin) ?? (contact.bodyB.node as? Coin) {
                coin.removeFromParent()
                state.currentCoinsEarned += 1
                run(SKAction.playSoundFileNamed("coin.wav", waitForCompletion: false))
            }
        case PhysicsCategory.player | PhysicsCategory.nitro:
            if let nitro = (contact.bodyA.node as? NitroItem) ?? (contact.bodyB.node as? NitroItem) {
                nitro.removeFromParent()
                player.nitroCharges += 1
            }
        default:
            break
        }
    }
}

// MARK: - Game Over Overlay

private final class GameOverOverlay: SKNode {
    enum Action {
        case retry
        case garage
        case menu
    }

    private let callback: (Action) -> Void

    init(size: CGSize, score: Int, best: Int, coins: Int, callback: @escaping (Action) -> Void) {
        self.callback = callback
        super.init()

        let background = SKShapeNode(rectOf: size)
        background.fillColor = UIColor.black.withAlphaComponent(0.7)
        background.strokeColor = .clear
        addChild(background)

        let title = SKLabelNode(text: "Game Over")
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 42
        title.position = CGPoint(x: 0, y: size.height / 4)
        addChild(title)

        let scoreLabel = SKLabelNode(text: "Score: \(score)")
        scoreLabel.position = CGPoint(x: 0, y: size.height / 8)
        addChild(scoreLabel)

        let bestLabel = SKLabelNode(text: "Best: \(best)")
        bestLabel.position = CGPoint(x: 0, y: size.height / 12)
        addChild(bestLabel)

        let coinsLabel = SKLabelNode(text: "+\(coins) coins")
        coinsLabel.position = CGPoint(x: 0, y: 0)
        addChild(coinsLabel)

        let retry = UIHelpers.buttonNode(title: "Retry") { [weak self] in self?.callback(.retry) }
        retry.position = CGPoint(x: 0, y: -size.height / 8)
        addChild(retry)

        let garage = UIHelpers.buttonNode(title: "Garage") { [weak self] in self?.callback(.garage) }
        garage.position = CGPoint(x: 0, y: -size.height / 5)
        addChild(garage)

        let menu = UIHelpers.buttonNode(title: "Menu") { [weak self] in self?.callback(.menu) }
        menu.position = CGPoint(x: 0, y: -size.height / 3)
        addChild(menu)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class PauseOverlay: SKNode {
    enum Action {
        case resume
        case garage
        case menu
    }

    private let callback: (Action) -> Void

    init(size: CGSize, callback: @escaping (Action) -> Void) {
        self.callback = callback
        super.init()

        let background = SKShapeNode(rectOf: size)
        background.fillColor = UIColor.black.withAlphaComponent(0.6)
        background.strokeColor = .clear
        addChild(background)

        let title = SKLabelNode(text: "Paused")
        title.fontName = "AvenirNext-Bold"
        title.fontSize = 38
        title.position = CGPoint(x: 0, y: size.height / 6)
        addChild(title)

        let resume = UIHelpers.buttonNode(title: "Resume") { [weak self] in self?.callback(.resume) }
        resume.position = CGPoint(x: 0, y: 0)
        addChild(resume)

        let garage = UIHelpers.buttonNode(title: "Garage") { [weak self] in self?.callback(.garage) }
        garage.position = CGPoint(x: 0, y: -size.height / 8)
        addChild(garage)

        let menu = UIHelpers.buttonNode(title: "Menu") { [weak self] in self?.callback(.menu) }
        menu.position = CGPoint(x: 0, y: -size.height / 4)
        addChild(menu)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
