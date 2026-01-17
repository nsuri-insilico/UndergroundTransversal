import SwiftUI

struct MainMenuView: View {
    @Bindable var gameState: GameState

    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: Double = 0
    @State private var buttonsOffset: CGFloat = 50
    @State private var buttonsOpacity: Double = 0
    @State private var characterFloat: CGFloat = 0
    @State private var particlePhase: Double = 0

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Animated background
                backgroundView

                // Floating particles
                particleOverlay

                VStack(spacing: 0) {
                    // Top bar with coins and settings
                    topBar
                        .padding(.top, geometry.safeAreaInsets.top + 10)

                    Spacer()

                    // Game logo
                    logoSection

                    Spacer()

                    // Character showcase
                    characterShowcase

                    Spacer()

                    // Play button
                    playButton
                        .padding(.bottom, 20)

                    // Bottom menu buttons
                    bottomMenuButtons
                        .padding(.bottom, geometry.safeAreaInsets.bottom + 20)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            startAnimations()
        }
    }

    // MARK: - Background
    private var backgroundView: some View {
        ZStack {
            LinearGradient.menuBackgroundGradient
                .ignoresSafeArea()

            // Animated gradient orbs
            Circle()
                .fill(Color.gamePurple.opacity(0.3))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: -100, y: -200)

            Circle()
                .fill(Color.gameBlue.opacity(0.2))
                .frame(width: 250, height: 250)
                .blur(radius: 60)
                .offset(x: 150, y: 100)

            Circle()
                .fill(Color.gameCyan.opacity(0.15))
                .frame(width: 200, height: 200)
                .blur(radius: 50)
                .offset(x: -50, y: 300)
        }
    }

    // MARK: - Particles
    private var particleOverlay: some View {
        GeometryReader { geometry in
            ForEach(0..<15, id: \.self) { index in
                Circle()
                    .fill(particleColor(for: index))
                    .frame(width: CGFloat.random(in: 4...8))
                    .position(
                        x: particleX(index: index, width: geometry.size.width),
                        y: particleY(index: index, height: geometry.size.height)
                    )
                    .opacity(0.6)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                particlePhase = 1
            }
        }
    }

    private func particleColor(for index: Int) -> Color {
        let colors: [Color] = [.gameYellow, .gameCyan, .gamePink, .gameGreen]
        return colors[index % colors.count]
    }

    private func particleX(index: Int, width: CGFloat) -> CGFloat {
        let baseX = CGFloat(index) / 15.0 * width
        let offset = sin(particlePhase * .pi * 2 + Double(index)) * 30
        return baseX + offset
    }

    private func particleY(index: Int, height: CGFloat) -> CGFloat {
        let speed = Double(index % 3 + 1) * 0.3
        let baseY = (particlePhase * speed).truncatingRemainder(dividingBy: 1.0)
        return CGFloat(baseY) * height
    }

    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            // Coins
            CoinDisplay(amount: gameState.totalCoins, size: .medium)

            Spacer()

            // Settings button
            Button(action: { gameState.openSettings() }) {
                Image(systemName: "gearshape.fill")
            }
            .buttonStyle(IconButtonStyle(size: 44))
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Logo Section
    private var logoSection: some View {
        VStack(spacing: 8) {
            // Main title
            Text("UNDERGROUND")
                .font(.gameTitle(42))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .gameCyan],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .gameCyan.opacity(0.5), radius: 10)

            Text("TRANSVERSAL")
                .font(.gameTitle(32))
                .foregroundStyle(.gameYellow)
                .shadow(color: .gameYellow.opacity(0.5), radius: 8)

            // High score
            HStack(spacing: 6) {
                Image(systemName: "crown.fill")
                    .foregroundStyle(.gameYellow)
                Text("Best: \(gameState.formatScore(gameState.highScore))")
                    .font(.gameBody(16))
                    .foregroundStyle(.gameTextSecondary)
            }
            .padding(.top, 8)
        }
        .scaleEffect(logoScale)
        .opacity(logoOpacity)
    }

    // MARK: - Character Showcase
    private var characterShowcase: some View {
        VStack(spacing: 16) {
            // Character preview
            ZStack {
                // Glow background
                Circle()
                    .fill(gameState.selectedCharacter.color.opacity(0.2))
                    .frame(width: 150, height: 150)
                    .blur(radius: 30)

                // Character
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    gameState.selectedCharacter.color.opacity(0.3),
                                    gameState.selectedCharacter.color.opacity(0.1)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 120, height: 120)

                    Image(systemName: gameState.selectedCharacter.icon)
                        .font(.system(size: 56, weight: .medium))
                        .foregroundStyle(gameState.selectedCharacter.color)
                }
                .offset(y: characterFloat)
            }

            // Character name
            Text(gameState.selectedCharacter.name)
                .font(.gameHeadline(20))
                .foregroundStyle(.white)

            // Change character button
            Button(action: { gameState.openCharacterSelect() }) {
                HStack(spacing: 8) {
                    Image(systemName: "person.2.fill")
                    Text("Characters")
                }
            }
            .buttonStyle(SecondaryButtonStyle())
        }
        .offset(y: buttonsOffset)
        .opacity(buttonsOpacity)
    }

    // MARK: - Play Button
    private var playButton: some View {
        Button(action: {
            gameState.startGame()
        }) {
            HStack(spacing: 12) {
                Image(systemName: "play.fill")
                    .font(.system(size: 24, weight: .bold))
                Text("PLAY")
                    .font(.gameTitle(28))
            }
            .frame(width: 200)
        }
        .buttonStyle(GameButtonStyle())
        .offset(y: buttonsOffset)
        .opacity(buttonsOpacity)
    }

    // MARK: - Bottom Menu
    private var bottomMenuButtons: some View {
        HStack(spacing: 20) {
            MenuIconButton(icon: "trophy.fill", label: "Missions", color: .gameOrange) {
                // Open missions
            }

            MenuIconButton(icon: "gift.fill", label: "Daily", color: .gamePink) {
                // Open daily rewards
            }

            MenuIconButton(icon: "cart.fill", label: "Shop", color: .gameGreen) {
                // Open shop
            }

            MenuIconButton(icon: "chart.bar.fill", label: "Stats", color: .gameBlue) {
                // Open stats
            }
        }
        .offset(y: buttonsOffset)
        .opacity(buttonsOpacity)
    }

    // MARK: - Animations
    private func startAnimations() {
        // Logo entrance
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }

        // Buttons entrance
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.3)) {
            buttonsOffset = 0
            buttonsOpacity = 1.0
        }

        // Character floating
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            characterFloat = -10
        }
    }
}

// MARK: - Menu Icon Button
struct MenuIconButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 56, height: 56)
                        .overlay(
                            Circle()
                                .stroke(color.opacity(0.4), lineWidth: 2)
                        )

                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(color)
                }

                Text(label)
                    .font(.gameCaption(11))
                    .foregroundStyle(.gameTextSecondary)
            }
            .scaleEffect(isPressed ? 0.9 : 1.0)
        }
        .buttonStyle(.plain)
        .onLongPressGesture(minimumDuration: .infinity, pressing: { pressing in
            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

#Preview {
    MainMenuView(gameState: GameState())
}
