import SwiftUI

struct GameHUDView: View {
    @Bindable var gameState: GameState

    @State private var scoreScale: CGFloat = 1.0
    @State private var coinPop: Bool = false
    @State private var lastScore: Int = 0
    @State private var lastCoins: Int = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Top gradient overlay for readability
                VStack {
                    LinearGradient.hudGradient
                        .frame(height: 150)
                    Spacer()
                }
                .ignoresSafeArea()

                VStack {
                    // Top HUD bar
                    topHUDBar
                        .padding(.top, geometry.safeAreaInsets.top + 10)
                        .padding(.horizontal, 20)

                    Spacer()

                    // Active power-ups (right side)
                    HStack {
                        Spacer()
                        activePowerUps
                            .padding(.trailing, 20)
                    }

                    Spacer()

                    // Bottom info (distance)
                    bottomInfo
                        .padding(.bottom, geometry.safeAreaInsets.bottom + 20)
                }
            }
        }
        .ignoresSafeArea()
        .onChange(of: gameState.currentScore) { oldValue, newValue in
            if newValue > oldValue {
                animateScorePop()
            }
            lastScore = newValue
        }
        .onChange(of: gameState.sessionCoins) { oldValue, newValue in
            if newValue > oldValue {
                animateCoinPop()
            }
            lastCoins = newValue
        }
    }

    // MARK: - Top HUD Bar
    private var topHUDBar: some View {
        HStack(alignment: .top) {
            // Left side: Score
            VStack(alignment: .leading, spacing: 8) {
                // Main score
                ScoreDisplay(
                    score: gameState.currentScore,
                    size: .medium,
                    showMultiplier: gameState.multiplier > 1 ? gameState.multiplier : nil,
                    animated: true
                )
                .scaleEffect(scoreScale)

                // Coins collected this run
                CoinDisplay(
                    amount: gameState.sessionCoins,
                    showPlus: true,
                    size: .small,
                    animated: true
                )
                .scaleEffect(coinPop ? 1.2 : 1.0)
            }

            Spacer()

            // Right side: Pause button
            Button(action: { gameState.pauseGame() }) {
                Image(systemName: "pause.fill")
            }
            .buttonStyle(IconButtonStyle(size: 50, backgroundColor: .black.opacity(0.5)))
        }
    }

    // MARK: - Active Power-Ups
    private var activePowerUps: some View {
        VStack(alignment: .trailing, spacing: 8) {
            ForEach(Array(gameState.activePowerUps.keys), id: \.self) { powerUp in
                if let remaining = gameState.activePowerUps[powerUp] {
                    PowerUpIndicator(
                        powerUp: powerUp,
                        remainingTime: remaining,
                        totalDuration: 10.0 // Default duration
                    )
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: gameState.activePowerUps.count)
    }

    // MARK: - Bottom Info
    private var bottomInfo: some View {
        HStack {
            // Distance
            HStack(spacing: 8) {
                Image(systemName: "figure.run")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.gameCyan)

                Text("\(gameState.distanceRun)m")
                    .font(.gameScore(20))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.4))
            )

            Spacer()
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Animations
    private func animateScorePop() {
        withAnimation(.spring(response: 0.15, dampingFraction: 0.5)) {
            scoreScale = 1.1
        }
        withAnimation(.spring(response: 0.15, dampingFraction: 0.5).delay(0.1)) {
            scoreScale = 1.0
        }
    }

    private func animateCoinPop() {
        withAnimation(.spring(response: 0.15, dampingFraction: 0.5)) {
            coinPop = true
        }
        withAnimation(.spring(response: 0.15, dampingFraction: 0.5).delay(0.1)) {
            coinPop = false
        }
    }
}

// MARK: - Countdown Overlay
struct CountdownOverlay: View {
    @State private var countdown: Int = 3
    @State private var scale: CGFloat = 2.0
    @State private var opacity: Double = 0

    let onComplete: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            Text(countdown > 0 ? "\(countdown)" : "GO!")
                .font(.gameTitle(120))
                .foregroundStyle(.white)
                .scaleEffect(scale)
                .opacity(opacity)
                .glow(color: countdown > 0 ? .gameCyan : .gameGreen, radius: 30)
        }
        .onAppear {
            startCountdown()
        }
    }

    private func startCountdown() {
        animateNumber()

        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if countdown > 0 {
                countdown -= 1
                animateNumber()
            } else {
                timer.invalidate()
                withAnimation(.easeOut(duration: 0.3)) {
                    opacity = 0
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onComplete()
                }
            }
        }
    }

    private func animateNumber() {
        scale = 2.0
        opacity = 0

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            scale = 1.0
            opacity = 1.0
        }

        withAnimation(.easeIn(duration: 0.2).delay(0.7)) {
            opacity = 0
        }
    }
}

#Preview {
    ZStack {
        // Simulated game background
        LinearGradient(
            colors: [.purple, .blue, .cyan],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        GameHUDView(gameState: {
            let state = GameState()
            state.currentScore = 12450
            state.sessionCoins = 45
            state.distanceRun = 892
            state.multiplier = 2
            state.activePowerUps = [.magnet: 5.5, .shield: 8.0]
            return state
        }())
    }
}
