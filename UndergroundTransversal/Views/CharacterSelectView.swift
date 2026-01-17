import SwiftUI

struct CharacterSelectView: View {
    @Bindable var gameState: GameState

    @State private var selectedIndex: Int = 0
    @State private var dragOffset: CGFloat = 0
    @State private var showUnlockAlert: Bool = false
    @State private var characterToUnlock: GameCharacter?

    private let cardWidth: CGFloat = 140
    private let cardSpacing: CGFloat = 16

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                backgroundView

                VStack(spacing: 0) {
                    // Header
                    header
                        .padding(.top, geometry.safeAreaInsets.top + 10)

                    Spacer()

                    // Character preview
                    characterPreview

                    Spacer()

                    // Character carousel
                    characterCarousel(geometry: geometry)

                    Spacer()

                    // Select button
                    selectButton
                        .padding(.bottom, geometry.safeAreaInsets.bottom + 20)
                }
            }
        }
        .ignoresSafeArea()
        .alert("Unlock Character", isPresented: $showUnlockAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Unlock") {
                if let character = characterToUnlock {
                    _ = gameState.unlockCharacter(character)
                }
            }
        } message: {
            if let character = characterToUnlock {
                Text("Unlock \(character.name) for \(character.price) coins?")
            }
        }
        .onAppear {
            // Find currently selected character index
            if let index = GameCharacter.allCharacters.firstIndex(where: { $0.id == gameState.selectedCharacter.id }) {
                selectedIndex = index
            }
        }
    }

    // MARK: - Background
    private var backgroundView: some View {
        ZStack {
            LinearGradient.menuBackgroundGradient
                .ignoresSafeArea()

            // Accent glow based on selected character
            Circle()
                .fill(currentCharacter.color.opacity(0.3))
                .frame(width: 400, height: 400)
                .blur(radius: 100)
                .offset(y: -100)
        }
    }

    private var currentCharacter: GameCharacter {
        GameCharacter.allCharacters[selectedIndex]
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            // Back button
            Button(action: { gameState.goToMainMenu() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.15)))
            }

            Spacer()

            Text("CHARACTERS")
                .font(.gameHeadline(24))
                .foregroundStyle(.white)

            Spacer()

            // Coins display
            CoinDisplay(amount: gameState.totalCoins, size: .small)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Character Preview
    private var characterPreview: some View {
        VStack(spacing: 20) {
            // Large character display
            ZStack {
                // Background glow
                Circle()
                    .fill(currentCharacter.color.opacity(0.2))
                    .frame(width: 200, height: 200)
                    .blur(radius: 40)

                // Character circle
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    currentCharacter.color.opacity(0.4),
                                    currentCharacter.color.opacity(0.1)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 180, height: 180)
                        .overlay(
                            Circle()
                                .stroke(currentCharacter.color.opacity(0.5), lineWidth: 3)
                        )

                    if currentCharacter.isUnlocked {
                        Image(systemName: currentCharacter.icon)
                            .font(.system(size: 80, weight: .medium))
                            .foregroundStyle(currentCharacter.color)
                    } else {
                        // Locked state
                        ZStack {
                            Image(systemName: currentCharacter.icon)
                                .font(.system(size: 80, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.2))

                            Image(systemName: "lock.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                }
            }

            // Character name
            Text(currentCharacter.name)
                .font(.gameTitle(32))
                .foregroundStyle(.white)

            // Status or price
            if currentCharacter.isUnlocked {
                if currentCharacter.id == gameState.selectedCharacter.id {
                    Label("Currently Selected", systemImage: "checkmark.circle.fill")
                        .font(.gameBody(14))
                        .foregroundStyle(.gameGreen)
                } else {
                    Text("Owned")
                        .font(.gameBody(14))
                        .foregroundStyle(.gameTextSecondary)
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "dollarsign.circle.fill")
                        .foregroundStyle(.coinGold)
                    Text("\(currentCharacter.price)")
                        .font(.gameHeadline(18))
                        .foregroundStyle(.coinGold)
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedIndex)
    }

    // MARK: - Character Carousel
    private func characterCarousel(geometry: GeometryProxy) -> some View {
        let characters = GameCharacter.allCharacters
        let totalWidth = CGFloat(characters.count) * (cardWidth + cardSpacing) - cardSpacing
        let centerOffset = (geometry.size.width - cardWidth) / 2
        let baseOffset = -CGFloat(selectedIndex) * (cardWidth + cardSpacing) + centerOffset

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: cardSpacing) {
                ForEach(Array(characters.enumerated()), id: \.element.id) { index, character in
                    CharacterCard(
                        character: character,
                        isSelected: index == selectedIndex,
                        onSelect: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedIndex = index
                            }
                        },
                        onUnlock: {
                            characterToUnlock = character
                            showUnlockAlert = true
                        }
                    )
                    .scaleEffect(index == selectedIndex ? 1.0 : 0.9)
                    .opacity(index == selectedIndex ? 1.0 : 0.7)
                }
            }
            .padding(.horizontal, centerOffset)
        }
        .frame(height: 180)
    }

    // MARK: - Select Button
    private var selectButton: some View {
        Group {
            if currentCharacter.isUnlocked {
                if currentCharacter.id != gameState.selectedCharacter.id {
                    Button(action: {
                        gameState.selectCharacter(currentCharacter)
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                            Text("SELECT")
                        }
                        .frame(width: 200)
                    }
                    .buttonStyle(GameButtonStyle())
                } else {
                    Button(action: { gameState.goToMainMenu() }) {
                        HStack(spacing: 12) {
                            Image(systemName: "play.fill")
                            Text("PLAY")
                        }
                        .frame(width: 200)
                    }
                    .buttonStyle(GameButtonStyle())
                }
            } else {
                Button(action: {
                    characterToUnlock = currentCharacter
                    showUnlockAlert = true
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "lock.open.fill")
                        Text("UNLOCK")
                    }
                    .frame(width: 200)
                }
                .buttonStyle(GameButtonStyle(
                    gradient: LinearGradient.goldGradient,
                    shadowColor: .coinGold
                ))
                .disabled(gameState.totalCoins < currentCharacter.price)
                .opacity(gameState.totalCoins >= currentCharacter.price ? 1.0 : 0.5)
            }
        }
    }
}

#Preview {
    CharacterSelectView(gameState: GameState())
}
