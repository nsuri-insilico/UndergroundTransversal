//
//  ContentView.swift
//  UndergroundTransversal
//
//  Created by Numan Suri on 1/16/26.
//

import SwiftUI

struct ContentView: View {
    @State private var gameState = GameState()

    var body: some View {
        ZStack {
            // Main content based on game state
            switch gameState.currentScreen {
            case .mainMenu:
                MainMenuView(gameState: gameState)
                    .transition(.opacity)

            case .playing:
                GameplayView(gameState: gameState)
                    .transition(.opacity)

            case .paused:
                // Show gameplay with pause overlay
                GameplayView(gameState: gameState)
                PauseMenuView(gameState: gameState)
                    .transition(.opacity)

            case .gameOver:
                GameplayView(gameState: gameState)
                GameOverView(gameState: gameState)
                    .transition(.opacity)

            case .characterSelect:
                CharacterSelectView(gameState: gameState)
                    .transition(.move(edge: .trailing))

            case .settings:
                SettingsView(gameState: gameState)
                    .transition(.move(edge: .trailing))

            case .loading, .shop:
                // Placeholder for other screens
                MainMenuView(gameState: gameState)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: gameState.currentScreen)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Gameplay View (Simulated game background)
struct GameplayView: View {
    @Bindable var gameState: GameState

    @State private var backgroundOffset: CGFloat = 0
    @State private var trackLines: [TrackLine] = []

    struct TrackLine: Identifiable {
        let id = UUID()
        var offset: CGFloat
        let lane: Int
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Animated subway background
                subwayBackground(geometry: geometry)

                // HUD overlay
                if gameState.currentScreen == .playing {
                    GameHUDView(gameState: gameState)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            if gameState.currentScreen == .playing {
                startGameLoop()
            }
        }
        .onChange(of: gameState.currentScreen) { _, newValue in
            if newValue == .playing {
                startGameLoop()
            }
        }
    }

    // MARK: - Subway Background
    private func subwayBackground(geometry: GeometryProxy) -> some View {
        ZStack {
            // Dark gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.15),
                    Color(red: 0.05, green: 0.08, blue: 0.12),
                    Color(red: 0.02, green: 0.05, blue: 0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            // Tunnel walls
            tunnelWalls(geometry: geometry)

            // Moving track lines
            movingTrackLines(geometry: geometry)

            // Tracks
            tracksView(geometry: geometry)

            // Lane markers
            laneMarkers(geometry: geometry)

            // Ambient lights
            ambientLights(geometry: geometry)
        }
    }

    private func tunnelWalls(geometry: GeometryProxy) -> some View {
        ZStack {
            // Left wall
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.15, green: 0.12, blue: 0.1), Color(red: 0.08, green: 0.06, blue: 0.05)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 60)
                .position(x: 30, y: geometry.size.height / 2)

            // Right wall
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.08, green: 0.06, blue: 0.05), Color(red: 0.15, green: 0.12, blue: 0.1)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 60)
                .position(x: geometry.size.width - 30, y: geometry.size.height / 2)
        }
    }

    private func movingTrackLines(geometry: GeometryProxy) -> some View {
        ForEach(0..<10, id: \.self) { index in
            Rectangle()
                .fill(Color.white.opacity(0.1))
                .frame(width: geometry.size.width - 120, height: 2)
                .position(
                    x: geometry.size.width / 2,
                    y: CGFloat(index) * 80 + backgroundOffset.truncatingRemainder(dividingBy: 80)
                )
        }
    }

    private func tracksView(geometry: GeometryProxy) -> some View {
        HStack(spacing: 0) {
            Spacer()

            ForEach(0..<4, id: \.self) { _ in
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 4)

                Spacer()
            }
        }
        .padding(.horizontal, 60)
        .frame(height: geometry.size.height)
    }

    private func laneMarkers(geometry: GeometryProxy) -> some View {
        HStack {
            Spacer()

            ForEach(0..<3, id: \.self) { lane in
                ZStack {
                    // Lane glow
                    Rectangle()
                        .fill(laneColor(lane).opacity(0.1))
                        .frame(width: 80)

                    // Center line
                    Rectangle()
                        .fill(laneColor(lane).opacity(0.3))
                        .frame(width: 2)
                }
                .frame(width: (geometry.size.width - 120) / 3)

                if lane < 2 {
                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 1)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 60)
    }

    private func laneColor(_ lane: Int) -> Color {
        switch lane {
        case 0: return .gameCyan
        case 1: return .gameYellow
        case 2: return .gamePink
        default: return .white
        }
    }

    private func ambientLights(geometry: GeometryProxy) -> some View {
        ZStack {
            // Overhead lights
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(Color.gameYellow.opacity(0.15))
                    .frame(width: 100, height: 100)
                    .blur(radius: 30)
                    .position(
                        x: geometry.size.width / 2,
                        y: CGFloat(index) * 200 + backgroundOffset.truncatingRemainder(dividingBy: 200) - 100
                    )
            }

            // Side lights
            ForEach(0..<8, id: \.self) { index in
                Circle()
                    .fill(Color.gameCyan.opacity(0.1))
                    .frame(width: 60, height: 60)
                    .blur(radius: 20)
                    .position(
                        x: index % 2 == 0 ? 40 : geometry.size.width - 40,
                        y: CGFloat(index) * 150 + backgroundOffset.truncatingRemainder(dividingBy: 150)
                    )
            }
        }
    }

    // MARK: - Game Loop
    private func startGameLoop() {
        // Simulate game progress
        Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0, repeats: true) { timer in
            guard gameState.currentScreen == .playing else {
                timer.invalidate()
                return
            }

            // Move background
            backgroundOffset += 5

            // Update score
            gameState.currentScore += Int.random(in: 1...3) * gameState.multiplier
            gameState.distanceRun += 1

            // Occasionally add coins
            if Int.random(in: 0...30) == 0 {
                gameState.sessionCoins += 1
            }

            // Randomly end game for demo (remove in real implementation)
            if gameState.distanceRun > 500 && Int.random(in: 0...500) == 0 {
                gameState.endGame()
            }
        }
    }
}

#Preview {
    ContentView()
}
