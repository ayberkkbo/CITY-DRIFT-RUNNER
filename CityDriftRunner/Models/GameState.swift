import Foundation
import CoreGraphics

/// Central store for persistent and runtime data.
final class GameState {
    static let shared = GameState()

    private let progressKey = "cdr.progress"
    private let settingsKey = "cdr.settings"
    private let carsKey = "cdr.cars"

    private(set) var availableCars: [CarStats]
    private(set) var playerProgress: PlayerProgress
    var settings: SettingsModel

    var currentScore: Int = 0
    var currentDistance: CGFloat = 0
    var currentCoinsEarned: Int = 0

    private init() {
        availableCars = GameState.defaultCars
        playerProgress = GameState.defaultProgress
        settings = SettingsModel(soundEnabled: true, hapticsEnabled: true, controlMode: .touch)
        loadFromDisk()
    }

    func save() {
        let encoder = JSONEncoder()
        if let progressData = try? encoder.encode(playerProgress) {
            UserDefaults.standard.set(progressData, forKey: progressKey)
        }
        if let settingsData = try? encoder.encode(settings) {
            UserDefaults.standard.set(settingsData, forKey: settingsKey)
        }
        if let carsData = try? encoder.encode(availableCars) {
            UserDefaults.standard.set(carsData, forKey: carsKey)
        }
    }

    private func loadFromDisk() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: progressKey),
           let progress = try? decoder.decode(PlayerProgress.self, from: data) {
            playerProgress = progress
        }
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let settings = try? decoder.decode(SettingsModel.self, from: data) {
            self.settings = settings
        }
        if let data = UserDefaults.standard.data(forKey: carsKey),
           let cars = try? decoder.decode([CarStats].self, from: data) {
            availableCars = cars
        }
    }

    func addCoins(_ amount: Int) {
        playerProgress.totalCoins += amount
        save()
    }

    func updateBestScore(_ score: Int) {
        if score > playerProgress.bestScore {
            playerProgress.bestScore = score
            save()
        }
    }

    func selectCar(_ id: String) {
        guard availableCars.contains(where: { $0.id == id }),
              playerProgress.unlockedCarIDs.contains(id) else { return }
        playerProgress.selectedCarID = id
        save()
    }

    func unlockCar(_ id: String, price: Int) -> Bool {
        guard !playerProgress.unlockedCarIDs.contains(id),
              playerProgress.totalCoins >= price else { return false }
        playerProgress.totalCoins -= price
        playerProgress.unlockedCarIDs.insert(id)
        playerProgress.selectedCarID = id
        save()
        return true
    }

    func upgradeCar(id: String, type: UpgradeType) -> Bool {
        guard let index = availableCars.firstIndex(where: { $0.id == id }) else { return false }
        var car = availableCars[index]
        let cost = type.cost(for: car)
        guard playerProgress.totalCoins >= cost else { return false }
        playerProgress.totalCoins -= cost
        type.apply(to: &car)
        availableCars[index] = car
        save()
        return true
    }

    func carForSelectedID() -> CarStats {
        availableCars.first(where: { $0.id == playerProgress.selectedCarID }) ?? GameState.defaultCars[0]
    }

    func resetRunState() {
        currentScore = 0
        currentDistance = 0
        currentCoinsEarned = 0
    }
}

enum UpgradeType {
    case engine
    case tires
    case nitro

    func cost(for car: CarStats) -> Int {
        switch self {
        case .engine:
            return 200 * (car.engineLevel + 1)
        case .tires:
            return 150 * (car.tiresLevel + 1)
        case .nitro:
            return 180 * (car.nitroLevel + 1)
        }
    }

    func apply(to car: inout CarStats) {
        switch self {
        case .engine:
            car.engineLevel += 1
        case .tires:
            car.tiresLevel += 1
        case .nitro:
            car.nitroLevel += 1
        }
    }
}

private extension GameState {
    static let defaultCars: [CarStats] = [
        CarStats(id: "basic", displayName: "Basic Car", baseSpeed: 220, handling: 1.0, nitroEfficiency: 1.0, engineLevel: 0, tiresLevel: 0, nitroLevel: 0, basePrice: 0),
        CarStats(id: "sport", displayName: "Sport Car", baseSpeed: 260, handling: 1.2, nitroEfficiency: 1.2, engineLevel: 0, tiresLevel: 0, nitroLevel: 0, basePrice: 1500),
        CarStats(id: "suv", displayName: "Heavy SUV", baseSpeed: 210, handling: 0.9, nitroEfficiency: 0.8, engineLevel: 0, tiresLevel: 0, nitroLevel: 0, basePrice: 1200)
    ]

    static let defaultProgress = PlayerProgress(bestScore: 0,
                                                totalCoins: 0,
                                                unlockedCarIDs: ["basic"],
                                                selectedCarID: "basic")
}
