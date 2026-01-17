import SwiftUI

struct CharacterCard: View {
    let character: GameCharacter
    let isSelected: Bool
    var onSelect: () -> Void = {}
    var onUnlock: () -> Void = {}

    @State private var isPressed = false
    @State private var iconBounce = false

    var body: some View {
        Button(action: {
            if character.isUnlocked {
                onSelect()
            } else {
                onUnlock()
            }
        }) {
            VStack(spacing: 12) {
                // Character icon
                ZStack {
                    // Background circle
                    Circle()
                        .fill(
                            character.isUnlocked
                            ? character.color.opacity(0.3)
                            : Color.white.opacity(0.1)
                        )
                        .frame(width: 80, height: 80)

                    // Selection ring
                    if isSelected {
                        Circle()
                            .stroke(character.color, lineWidth: 3)
                            .frame(width: 88, height: 88)
                            .glow(color: character.color, radius: 8)
                    }

                    // Character icon
                    Image(systemName: character.icon)
                        .font(.system(size: 36, weight: .medium))
                        .foregroundStyle(
                            character.isUnlocked
                            ? character.color
                            : Color.white.opacity(0.4)
                        )
                        .offset(y: iconBounce ? -4 : 0)

                    // Lock overlay
                    if !character.isUnlocked {
                        Circle()
                            .fill(Color.black.opacity(0.5))
                            .frame(width: 80, height: 80)

                        Image(systemName: "lock.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }

                // Character name
                Text(character.name)
                    .font(.gameBody(14))
                    .foregroundStyle(
                        character.isUnlocked
                        ? .white
                        : .gameTextMuted
                    )

                // Price or selected indicator
                if character.isUnlocked {
                    if isSelected {
                        Text("SELECTED")
                            .font(.gameCaption(10))
                            .foregroundStyle(.gameGreen)
                            .tracking(1)
                    } else {
                        Text("OWNED")
                            .font(.gameCaption(10))
                            .foregroundStyle(.gameTextSecondary)
                            .tracking(1)
                    }
                } else {
                    // Price display
                    HStack(spacing: 4) {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(.coinGold)

                        Text(formatPrice(character.price))
                            .font(.gameCaption(12))
                            .foregroundStyle(.coinGold)
                    }
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 12)
            .frame(width: 120)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isSelected
                        ? character.color.opacity(0.15)
                        : Color.gameCardBackground
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected
                                ? character.color.opacity(0.5)
                                : Color.white.opacity(0.1),
                                lineWidth: isSelected ? 2 : 1
                            )
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(.plain)
        .onLongPressGesture(minimumDuration: .infinity, pressing: { pressing in
            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                isPressed = pressing
            }
        }, perform: {})
        .onAppear {
            if isSelected {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.5).repeatForever(autoreverses: true)) {
                    iconBounce = true
                }
            }
        }
    }

    private func formatPrice(_ price: Int) -> String {
        if price >= 1000 {
            return String(format: "%.0fK", Double(price) / 1000)
        }
        return "\(price)"
    }
}

#Preview {
    ZStack {
        Color.gameBackground.ignoresSafeArea()
        HStack(spacing: 16) {
            CharacterCard(
                character: GameCharacter.allCharacters[0],
                isSelected: true
            )
            CharacterCard(
                character: GameCharacter.allCharacters[2],
                isSelected: false
            )
            CharacterCard(
                character: GameCharacter.allCharacters[4],
                isSelected: false
            )
        }
    }
}
