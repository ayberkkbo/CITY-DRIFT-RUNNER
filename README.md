# City Drift Runner

A SpriteKit endless runner prototype for iOS 15+ written entirely in Swift. The game is built around three main scenes (menu, garage, gameplay) and showcases lane-based driving, nitro boosts, and a lightweight progression system.

## Project structure
```
CityDriftRunner/
├─ AppDelegate.swift
├─ GameViewController.swift
├─ Scenes/
│  ├─ MainMenuScene.swift
│  ├─ GameScene.swift
│  ├─ GarageScene.swift
│  └─ SettingsScene.swift
├─ Models/
│  ├─ PlayerCar.swift
│  ├─ ObstacleCar.swift
│  ├─ Coin.swift
│  ├─ NitroItem.swift
│  ├─ GameState.swift
│  └─ UpgradeModel.swift
├─ Utilities/
│  ├─ GameConstants.swift
│  ├─ PhysicsCategory.swift
│  └─ UIHelpers.swift
└─ Resources/
   └─ Assets.xcassets
```

## Features
- Portrait endless runner with three smooth lanes.
- Touch and tilt control modes with nitro boosts and simple HUD.
- Spawner logic for traffic, coins, and nitro pickups.
- Garage scene with purchasing, selection, and upgrades for multiple cars.
- Settings scene with audio, haptic, and control mode toggles.
- Persistent progress via `GameState` + `UserDefaults`.

## Building
1. Open **CityDriftRunner.xcodeproj** (or create an Xcode project and drop the `CityDriftRunner` sources in).
2. Ensure the deployment target is iOS 15.0 or newer.
3. Build & run on an iPhone simulator or device.

When creating a new Xcode project, choose the *Game* template with SpriteKit, replace the generated files with the contents of this repository, and include the `Resources/Assets.xcassets` folder.
