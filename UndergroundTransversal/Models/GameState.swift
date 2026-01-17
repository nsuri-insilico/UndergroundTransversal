import SwiftUI
import Observation

// MARK: - Game Screen States
enum GameScreen {
    case mainMenu
    case playing
    case paused
    case gameOver
    case characterSelect
    case settings
    case shop
}

// MARK: - Character Model
struct GameCharacter: Identifiable, Equatable {
    let id: String
    let name: String
    let icon: String
    let color: Color
    let isUnlocked: Bool
    let price: Int

    static let allCharacters: [GameCharacter] = [
        GameCharacter(id: "jake", name: "Jake", icon: "figure.run", color: .blue, isUnlocked: true, price: 0),
        GameCharacter(id: "tricky", name: "Tricky", icon: "figure.dance", color: .pink, isUnlocked: true, price: 0),
        GameCharacter(id: "fresh", name: "Fresh", icon: "figure.walk", color: .green, isUnlocked: false, price: 5000),
        GameCharacter(id: "spike", name: "Spike", icon: "figure.martial.arts", color: .red, isUnlocked: false, price: 12000),
        GameCharacter(id: "yutani", name: "Yutani", icon: "figure.skiing.crosscountry", color: .purple, isUnlocked: false, price: 25000),
        GameCharacter(id: "lucy", name: "Lucy", icon: "figure.roll", color: .orange, isUnlocked: false, price: 50000),
    ]
}

// MARK: - Power-Up Types
enum PowerUpType: String, CaseIterable {
    case magnet = "Magnet"
    case jetpack = "Jetpack"
    case multiplier = "2x Score"
    case shield = "Shield"

    var icon: String {
        switch self {
        case .magnet: return "magnet"
        case .jetpack: return "airplane"
        case .multiplier: return "star.fill"
        case .shield: return "shield.fill"
        }
    }

    var color: Color {
        switch self {
        case .magnet: return .red
        case .jetpack: return .blue
        case .multiplier: return .yellow
        case .shield: return .cyan
        }
    }
}

// MARK: - Mission Model
struct Mission: Identifiable {
    let id = UUID()
    let description: String
    let target: Int
    let current: Int
    let reward: Int

    var progress: Double {
        min(Double(current) / Double(target), 1.0)
    }

    var isComplete: Bool {
        current >= target
    }

    static let sampleMissions: [Mission] = [
        Mission(description: "Run 500 meters", target: 500, current: 320, reward: 500),
        Mission(description: "Collect 50 coins", target: 50, current: 50, reward: 250),
        Mission(description: "Score 10,000 points", target: 10000, current: 4500, reward: 1000),
    ]
}

// MARK: - Game State Observable
@Observable
class GameState {
    // Current screen
    var currentScreen: GameScreen = .mainMenu

    // Player stats
    var currentScore: Int = 0
    var highScore: Int = 125430
    var totalCoins: Int = 8750
    var sessionCoins: Int = 0
    var distanceRun: Int = 0
    var multiplier: Int = 1

    // Selected character
    var selectedCharacter: GameCharacter = GameCharacter.allCharacters[0]

    // Active power-ups
    var activePowerUps: [PowerUpType: TimeInterval] = [:]

    // Settings
    var musicEnabled: Bool = true
    var sfxEnabled: Bool = true
    var hapticEnabled: Bool = true
    var graphicsQuality: Int = 2 // 0: Low, 1: Medium, 2: High

    // Missions
    var currentMissions: [Mission] = Mission.sampleMissions

    // Animation states
    var isAnimating: Bool = false
    var showNewHighScore: Bool = false

    // MARK: - Game Actions

    func startGame() {
        currentScore = 0
        sessionCoins = 0
        distanceRun = 0
        multiplier = 1
        activePowerUps = [:]
        withAnimation(.easeInOut(duration: 0.3)) {
            currentScreen = .playing
        }
    }

    func pauseGame() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            currentScreen = .paused
        }
    }

    func resumeGame() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            currentScreen = .playing
        }
    }

    func endGame() {
        // Check for new high score
        if currentScore > highScore {
            highScore = currentScore
            showNewHighScore = true
        }

        // Add session coins to total
        totalCoins += sessionCoins

        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            currentScreen = .gameOver
        }
    }

    func goToMainMenu() {
        showNewHighScore = false
        withAnimation(.easeInOut(duration: 0.3)) {
            currentScreen = .mainMenu
        }
    }

    func openCharacterSelect() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            currentScreen = .characterSelect
        }
    }

    func openSettings() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            currentScreen = .settings
        }
    }

    func selectCharacter(_ character: GameCharacter) {
        guard character.isUnlocked else { return }
        selectedCharacter = character
    }

    func unlockCharacter(_ character: GameCharacter) -> Bool {
        guard !character.isUnlocked && totalCoins >= character.price else { return false }
        totalCoins -= character.price
        // In a real app, we'd update the character's unlocked state in persistent storage
        return true
    }

    // MARK: - Simulation (for demo purposes)

    func simulateGameplay() {
        // Simulate score increasing
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            guard let self = self, self.currentScreen == .playing else {
                timer.invalidate()
                return
            }
            self.currentScore += Int.random(in: 5...15) * self.multiplier
            self.distanceRun += Int.random(in: 1...3)

            // Occasionally add coins
            if Int.random(in: 0...10) == 0 {
                self.sessionCoins += 1
            }
        }
    }

    // MARK: - Formatting Helpers

    func formatNumber(_ number: Int) -> String {
        if number >= 1_000_000 {
            return String(format: "%.1fM", Double(number) / 1_000_000)
        } else if number >= 1_000 {
            return String(format: "%.1fK", Double(number) / 1_000)
        }
        return "\(number)"
    }

    func formatScore(_ score: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: score)) ?? "\(score)"
    }
}
