import SwiftUI

struct PauseMenuView: View {
    @Bindable var gameState: GameState

    @State private var menuScale: CGFloat = 0.8
    @State private var menuOpacity: Double = 0
    @State private var backgroundOpacity: Double = 0

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.7 * backgroundOpacity)
                .ignoresSafeArea()
                .onTapGesture {
                    // Tap outside to resume
                    gameState.resumeGame()
                }

            // Pause menu card
            VStack(spacing: 24) {
                // Title
                VStack(spacing: 8) {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.gameCyan)

                    Text("PAUSED")
                        .font(.gameTitle(32))
                        .foregroundStyle(.white)
                }

                // Current run stats
                currentRunStats

                Divider()
                    .background(Color.white.opacity(0.2))

                // Menu buttons
                VStack(spacing: 12) {
                    // Resume
                    Button(action: { gameState.resumeGame() }) {
                        HStack(spacing: 12) {
                            Image(systemName: "play.fill")
                            Text("RESUME")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(GameButtonStyle())

                    // Restart
                    Button(action: {
                        gameState.startGame()
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Restart")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    // Settings
                    Button(action: {
                        gameState.openSettings()
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "gearshape.fill")
                            Text("Settings")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle())

                    // Quit to Menu
                    Button(action: {
                        gameState.goToMainMenu()
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "house.fill")
                            Text("Main Menu")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
            }
            .gameCard(padding: 28, cornerRadius: 28)
            .frame(maxWidth: 320)
            .scaleEffect(menuScale)
            .opacity(menuOpacity)
        }
        .onAppear {
            startAnimations()
        }
    }

    // MARK: - Current Run Stats
    private var currentRunStats: some View {
        HStack(spacing: 24) {
            // Score
            VStack(spacing: 4) {
                Text("SCORE")
                    .font(.gameCaption(10))
                    .foregroundStyle(.gameTextSecondary)
                    .tracking(1)

                Text(gameState.formatScore(gameState.currentScore))
                    .font(.gameScore(24))
                    .foregroundStyle(.white)
            }

            // Divider
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 1, height: 40)

            // Distance
            VStack(spacing: 4) {
                Text("DISTANCE")
                    .font(.gameCaption(10))
                    .foregroundStyle(.gameTextSecondary)
                    .tracking(1)

                Text("\(gameState.distanceRun)m")
                    .font(.gameScore(24))
                    .foregroundStyle(.gameCyan)
            }

            // Divider
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(width: 1, height: 40)

            // Coins
            VStack(spacing: 4) {
                Text("COINS")
                    .font(.gameCaption(10))
                    .foregroundStyle(.gameTextSecondary)
                    .tracking(1)

                HStack(spacing: 4) {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundStyle(.coinGold)
                    Text("\(gameState.sessionCoins)")
                        .font(.gameScore(24))
                        .foregroundStyle(.coinGold)
                }
            }
        }
    }

    // MARK: - Animations
    private func startAnimations() {
        withAnimation(.easeOut(duration: 0.2)) {
            backgroundOpacity = 1
        }

        withAnimation(.spring(response: 0.4, dampingFraction: 0.7).delay(0.1)) {
            menuScale = 1.0
            menuOpacity = 1.0
        }
    }
}

#Preview {
    ZStack {
        // Simulated game background
        LinearGradient(
            colors: [.purple, .blue],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        PauseMenuView(gameState: {
            let state = GameState()
            state.currentScore = 8450
            state.sessionCoins = 32
            state.distanceRun = 567
            return state
        }())
    }
}
