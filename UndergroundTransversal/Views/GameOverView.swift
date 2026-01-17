import SwiftUI

struct GameOverView: View {
    @Bindable var gameState: GameState

    @State private var cardOffset: CGFloat = 300
    @State private var cardOpacity: Double = 0
    @State private var showScore = false
    @State private var showStats = false
    @State private var showButtons = false
    @State private var confettiActive = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Dimmed background
                Color.black.opacity(0.85)
                    .ignoresSafeArea()

                // Confetti for new high score
                if gameState.showNewHighScore && confettiActive {
                    ConfettiView()
                }

                // Main content
                VStack(spacing: 24) {
                    Spacer()

                    // Game Over title
                    gameOverTitle
                        .opacity(showScore ? 1 : 0)
                        .offset(y: showScore ? 0 : -20)

                    // Score card
                    scoreCard
                        .offset(y: cardOffset)
                        .opacity(cardOpacity)

                    // Stats row
                    statsRow
                        .opacity(showStats ? 1 : 0)
                        .offset(y: showStats ? 0 : 20)

                    Spacer()

                    // Action buttons
                    actionButtons
                        .opacity(showButtons ? 1 : 0)
                        .offset(y: showButtons ? 0 : 30)
                        .padding(.bottom, geometry.safeAreaInsets.bottom + 30)
                }
                .padding(.horizontal, 24)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            startAnimations()
        }
    }

    // MARK: - Game Over Title
    private var gameOverTitle: some View {
        VStack(spacing: 8) {
            if gameState.showNewHighScore {
                // New record celebration
                HStack(spacing: 8) {
                    Image(systemName: "star.fill")
                    Text("NEW RECORD!")
                    Image(systemName: "star.fill")
                }
                .font(.gameHeadline(18))
                .foregroundStyle(.gameYellow)
                .glow(color: .gameYellow, radius: 10)

                Text("AMAZING RUN!")
                    .font(.gameTitle(36))
                    .foregroundStyle(.white)
            } else {
                Text("GAME OVER")
                    .font(.gameTitle(42))
                    .foregroundStyle(.white)
            }
        }
    }

    // MARK: - Score Card
    private var scoreCard: some View {
        VStack(spacing: 20) {
            // Final Score
            VStack(spacing: 8) {
                Text("FINAL SCORE")
                    .font(.gameCaption(12))
                    .foregroundStyle(.gameTextSecondary)
                    .tracking(2)

                ScoreDisplay(
                    score: gameState.currentScore,
                    size: .hero,
                    animated: showScore,
                    glowColor: gameState.showNewHighScore ? .gameYellow : .gameCyan
                )
            }

            Divider()
                .background(Color.white.opacity(0.2))

            // High Score
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("HIGH SCORE")
                        .font(.gameCaption(10))
                        .foregroundStyle(.gameTextSecondary)
                        .tracking(1)

                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(.gameYellow)
                        Text(gameState.formatScore(gameState.highScore))
                            .font(.gameScore(24))
                            .foregroundStyle(gameState.showNewHighScore ? .gameYellow : .white)
                    }
                }

                Spacer()

                // Coins earned
                VStack(alignment: .trailing, spacing: 4) {
                    Text("COINS EARNED")
                        .font(.gameCaption(10))
                        .foregroundStyle(.gameTextSecondary)
                        .tracking(1)

                    CoinDisplay(amount: gameState.sessionCoins, showPlus: true, size: .medium)
                }
            }
        }
        .gameCard(padding: 24, cornerRadius: 24)
    }

    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 16) {
            StatCard(
                icon: "figure.run",
                value: "\(gameState.distanceRun)m",
                label: "Distance",
                color: .gameCyan
            )

            StatCard(
                icon: "bolt.fill",
                value: "×\(gameState.multiplier)",
                label: "Max Multi",
                color: .gameYellow
            )

            StatCard(
                icon: "flame.fill",
                value: "0",
                label: "Combo",
                color: .gameOrange
            )
        }
    }

    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 16) {
            // Play Again button
            Button(action: {
                gameState.startGame()
            }) {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 20, weight: .bold))
                    Text("PLAY AGAIN")
                        .font(.gameHeadline(20))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(GameButtonStyle())

            // Secondary buttons
            HStack(spacing: 16) {
                Button(action: {
                    gameState.goToMainMenu()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "house.fill")
                        Text("Menu")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle())

                Button(action: {
                    // Share score
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
    }

    // MARK: - Animations
    private func startAnimations() {
        // Card entrance
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.2)) {
            cardOffset = 0
            cardOpacity = 1
        }

        // Score reveal
        withAnimation(.easeOut(duration: 0.3).delay(0.5)) {
            showScore = true
        }

        // Stats reveal
        withAnimation(.easeOut(duration: 0.3).delay(0.8)) {
            showStats = true
        }

        // Buttons reveal
        withAnimation(.easeOut(duration: 0.3).delay(1.0)) {
            showButtons = true
        }

        // Confetti for new high score
        if gameState.showNewHighScore {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                confettiActive = true
            }
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(color)

            Text(value)
                .font(.gameHeadline(18))
                .foregroundStyle(.white)

            Text(label)
                .font(.gameCaption(10))
                .foregroundStyle(.gameTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

// MARK: - Confetti View
struct ConfettiView: View {
    @State private var particles: [(id: Int, x: CGFloat, y: CGFloat, color: Color, rotation: Double, scale: CGFloat)] = []

    var body: some View {
        GeometryReader { geometry in
            ForEach(particles, id: \.id) { particle in
                Rectangle()
                    .fill(particle.color)
                    .frame(width: 10, height: 10)
                    .scaleEffect(particle.scale)
                    .rotationEffect(.degrees(particle.rotation))
                    .position(x: particle.x, y: particle.y)
            }
        }
        .onAppear {
            createParticles()
        }
    }

    private func createParticles() {
        let colors: [Color] = [.gameYellow, .gamePink, .gameCyan, .gameGreen, .gameOrange, .gamePurple]

        for i in 0..<50 {
            let startX = CGFloat.random(in: 0...UIScreen.main.bounds.width)
            let particle = (
                id: i,
                x: startX,
                y: CGFloat(-50),
                color: colors.randomElement()!,
                rotation: Double.random(in: 0...360),
                scale: CGFloat.random(in: 0.5...1.5)
            )
            particles.append(particle)

            // Animate falling
            withAnimation(.easeIn(duration: Double.random(in: 2...4)).delay(Double.random(in: 0...1))) {
                if let index = particles.firstIndex(where: { $0.id == i }) {
                    particles[index].y = UIScreen.main.bounds.height + 100
                    particles[index].rotation += Double.random(in: 360...720)
                }
            }
        }
    }
}

#Preview {
    GameOverView(gameState: {
        let state = GameState()
        state.currentScore = 125430
        state.sessionCoins = 245
        state.distanceRun = 1523
        state.multiplier = 5
        state.showNewHighScore = true
        return state
    }())
}
